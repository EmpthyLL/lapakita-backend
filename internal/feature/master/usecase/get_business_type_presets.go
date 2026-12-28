package usecase

import (
	"context"
	"strings"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/master/dto"
	"lapakita-backend/pkg/api"
)

var permanenceOrder = []string{"permanent", "semi-permanent", "temporary"}

func (u *MasterUsecase) GetBusinessTypePresets(
	ctx context.Context,
	lang string,
	req *dto.GetBusinessTypePresetsRequest,
) ([]dto.BusinessTypeWithPresetsResponse, api.PaginationMeta, error) {
	activeLang := ResolveLanguage(req.Lang, lang)
	if activeLang != "id" && activeLang != "en" {
		activeLang = "en"
	}

	plainReq := &dto.GetBusinessTypesRequest{
		BasePaginationRequest: req.BasePaginationRequest,
		Search:                req.Search,
		Group:                 req.Group,
		Lang:                  activeLang,
	}

	businessTypes, meta, err := u.Repo.GetBusinessTypes(ctx, activeLang, plainReq)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	allPresets, err := u.Repo.GetActiveValuationPresets(ctx)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	presetsByBT := make(map[string][]entity.StallValuationPreset)
	for _, p := range allPresets {
		for _, btID := range p.ApplicableBusinessTypeIDs {
			presetsByBT[btID] = append(presetsByBT[btID], p)
		}
	}

	responses := make([]dto.BusinessTypeWithPresetsResponse, 0, len(businessTypes))
	for _, bt := range businessTypes {
		label := bt.LabelLang.ID
		groupName := bt.GroupNameLang.ID
		if activeLang == "en" {
			label = bt.LabelLang.EN
			groupName = bt.GroupNameLang.EN
		}
		if label == "" {
			label = bt.LabelLang.EN
		}
		if groupName == "" {
			groupName = bt.GroupNameLang.EN
		}

		btPresets := presetsByBT[bt.ID.String()]
		permGroups := make([]dto.PermanencePresetGroup, 0, len(permanenceOrder))
		for _, perm := range permanenceOrder {
			permGroups = append(permGroups, buildPermanenceGroup(perm, btPresets, u.ValuationUsecase))
		}

		responses = append(responses, dto.BusinessTypeWithPresetsResponse{
			ID:         api.EncodeResponse(bt.ID),
			Label:      label,
			GroupName:  groupName,
			Permanence: permGroups,
		})
	}

	return responses, meta, nil
}

func containsStr(slice []string, target string) bool {
	for _, s := range slice {
		if s == target {
			return true
		}
	}
	return false
}

func isAllowedCycleForPermanence(perm, cycleKey string) bool {
	if perm == "temporary" {
		return cycleKey == "event"
	}
	return cycleKey == "month" || cycleKey == "quarter" || cycleKey == "semester" || cycleKey == "year"
}

func stripLandmarkDistanceLabel(label string) string {
	if idx := strings.Index(label, " ("); idx > 0 {
		return strings.TrimSpace(label[:idx])
	}
	return label
}

func toPresetOption(p entity.StallValuationPreset) dto.PresetOption {
	return dto.PresetOption{
		Key:       p.PresetKey,
		Label:     p.Label,
		MinRange:  p.MinRange,
		MaxRange:  p.MaxRange,
		RangeUnit: p.RangeUnit,
	}
}

func buildPermanenceGroup(
	perm string,
	presets []entity.StallValuationPreset,
	valuationUsecase *ValuationUsecase,
) dto.PermanencePresetGroup {
	filtered := make([]entity.StallValuationPreset, 0, len(presets))
	for _, p := range presets {
		if containsStr(p.ApplicablePermanenceTypes, perm) {
			filtered = append(filtered, p)
		}
	}

	g := dto.PermanencePresetGroup{
		Permanence:     perm,
		PropertyTypes:  make([]dto.PresetOption, 0),
		Placements:     make([]dto.PresetOption, 0),
		FloorOptions:   make([]dto.PresetOption, 0),
		SizeOptions:    make([]dto.PresetOption, 0),
		OperatingHours: make([]dto.PresetOption, 0),
		OperatingDays:  make([]dto.PresetOption, 0),
		EventDurations: make([]dto.PresetOption, 0),
		AllowedCycles:  make([]dto.PresetOption, 0),
		Facilities:     make([]dto.PresetOption, 0),
		Landmarks:      make([]dto.PresetOption, 0),
	}

	seenLandmarks := make(map[string]bool)

	for _, p := range filtered {
		opt := toPresetOption(p)
		switch p.PresetCategory {
		case "property_type":
			g.PropertyTypes = append(g.PropertyTypes, opt)
		case "placement":
			g.Placements = append(g.Placements, opt)
		case "floor_rate":
			if perm == "permanent" && p.ParentID != nil {
				g.FloorOptions = append(g.FloorOptions, opt)
			}
		case "size_rate":
			if (perm == "permanent" || perm == "semi-permanent") && p.ParentID != nil {
				g.SizeOptions = append(g.SizeOptions, opt)
			}
		case "operating_hour":
			if perm != "permanent" && p.ParentID != nil {
				g.OperatingHours = append(g.OperatingHours, opt)
			}
		case "operating_days":
			if perm != "permanent" && p.ParentID != nil {
				g.OperatingDays = append(g.OperatingDays, opt)
			}
		case "event_duration":
			if perm == "temporary" && p.ParentID != nil {
				g.EventDurations = append(g.EventDurations, opt)
			}
		case "cycle_multiplier":
			if isAllowedCycleForPermanence(perm, p.PresetKey) {
				g.AllowedCycles = append(g.AllowedCycles, opt)
			}
		case "facility":
			g.Facilities = append(g.Facilities, opt)
		case "landmark":
			if !seenLandmarks[p.PresetKey] {
				seenLandmarks[p.PresetKey] = true
				g.Landmarks = append(g.Landmarks, dto.PresetOption{
					Key:   p.PresetKey,
					Label: stripLandmarkDistanceLabel(p.Label),
				})
			}
		}
	}

	g.EstimatedRange = valuationUsecase.CalculateEstimatedRange(perm, filtered)
	return g
}
