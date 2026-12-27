package usecase

import (
	"context"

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

func toPresetItem(p entity.StallValuationPreset) dto.PresetItem {
	return dto.PresetItem{
		Key:             p.PresetKey,
		Label:           p.Label,
		CalculationMode: p.CalculationMode,
		MinDistanceKm:   p.MinDistanceKm,
		MaxDistanceKm:   p.MaxDistanceKm,
		Range: dto.ValuationRange{
			Min: p.MinValue,
			Mid: p.MidValue,
			Max: p.MaxValue,
		},
	}
}

func buildPermanenceGroup(
	perm string,
	presets []entity.StallValuationPreset,
	valuationUsecase *ValuationUsecase,
) dto.PermanencePresetGroup {
	g := dto.PermanencePresetGroup{
		Permanence:      perm,
		Multiplier:      dto.ValuationRange{Min: 1, Mid: 1, Max: 1},
		DepositRate:     dto.ValuationRange{},
		PropertyTypes:   make([]dto.PresetItem, 0),
		Placements:      make([]dto.PresetItem, 0),
		OperatingHours:  make([]dto.PresetItem, 0),
		EventDurations:  make([]dto.PresetItem, 0),
		CycleMultiplier: make([]dto.PresetItem, 0),
		Facilities:      make([]dto.PresetItem, 0),
		Landmarks:       make([]dto.PresetItem, 0),
	}

	for _, p := range presets {
		if !containsStr(p.ApplicablePermanenceTypes, perm) {
			continue
		}

		item := toPresetItem(p)
		switch p.PresetCategory {
		case "permanence":
			if p.PresetKey == perm {
				g.Multiplier = item.Range
			}
		case "deposit_rate":
			if p.PresetKey == perm {
				g.DepositRate = item.Range
			}
		case "property_type":
			g.PropertyTypes = append(g.PropertyTypes, item)
		case "placement":
			g.Placements = append(g.Placements, item)
		case "floor_rate":
			if perm == "permanent" {
				g.FloorRate = &item
			}
		case "size_rate":
			if perm == "permanent" || perm == "semi-permanent" {
				g.SizeRate = &item
			}
		case "operating_hour":
			if perm != "permanent" {
				g.OperatingHours = append(g.OperatingHours, item)
			}
		case "operating_days":
			if perm != "permanent" {
				g.OperatingDays = &item
			}
		case "event_duration":
			if perm == "temporary" {
				g.EventDurations = append(g.EventDurations, item)
			}
		case "cycle_multiplier":
			if isAllowedCycleForPermanence(perm, p.PresetKey) {
				g.CycleMultiplier = append(g.CycleMultiplier, item)
			}
		case "facility":
			g.Facilities = append(g.Facilities, item)
		case "landmark":
			g.Landmarks = append(g.Landmarks, item)
		}
	}

	g.EstimatedRange = valuationUsecase.CalculateEstimatedRange(g)
	return g
}
