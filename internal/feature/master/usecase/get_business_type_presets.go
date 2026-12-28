package usecase

import (
	"context"
	"math"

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

		btID := bt.ID.String()
		btPresets := presetsByBT[btID]
		permGroups := make([]dto.PermanencePresetGroup, 0, len(permanenceOrder))
		for _, perm := range permanenceOrder {
			permGroups = append(permGroups, buildPermanenceGroup(perm, btID, btPresets, u.ValuationUsecase))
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

func extractMinMaxFromChildren(children []entity.StallValuationPreset, btID string, defaultMin, defaultMax float64) (float64, float64) {
	found := false
	minVal, maxVal := defaultMin, defaultMax
	for _, ch := range children {
		if len(ch.ApplicableBusinessTypeIDs) > 0 && !containsStr(ch.ApplicableBusinessTypeIDs, btID) {
			continue
		}
		if ch.MinRange != nil {
			if !found || *ch.MinRange < minVal {
				minVal = *ch.MinRange
			}
			found = true
		}
		if ch.MaxRange != nil {
			if !found || *ch.MaxRange > maxVal {
				maxVal = *ch.MaxRange
			}
			found = true
		} else if ch.MinRange != nil && !found {
			maxVal = *ch.MinRange
			found = true
		}
	}
	if !found {
		return defaultMin, defaultMax
	}
	return minVal, maxVal
}

func buildPermanenceGroup(
	perm string,
	btID string,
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
		Permanence:    perm,
		PropertyTypes: make([]string, 0),
		Facilities:    make([]string, 0),
		Landmarks:     make([]string, 0),
	}

	seenLandmarks := make(map[string]bool)
	bestPlacementKey := ""
	bestPlacementMid := -1.0

	floorMin, floorMax := 1.0, 2.0
	sizeMin, sizeMax := 10.0, 60.0
	openHoursMid := 10.0
	opsDaysMid := 6.0
	eventDaysMid := 7.0

	for _, p := range filtered {
		switch p.PresetCategory {
		case "property_type":
			g.PropertyTypes = append(g.PropertyTypes, p.PresetKey)
		case "placement":
			if p.MidValue > bestPlacementMid {
				bestPlacementMid = p.MidValue
				bestPlacementKey = p.PresetKey
			}
		case "facility":
			g.Facilities = append(g.Facilities, p.PresetKey)
		case "landmark":
			if !seenLandmarks[p.PresetKey] {
				seenLandmarks[p.PresetKey] = true
				g.Landmarks = append(g.Landmarks, p.PresetKey)
			}
		case "floor_rate":
			if perm == "permanent" {
				floorMin, floorMax = extractMinMaxFromChildren(p.Children, btID, 1, 2)
				g.FloorRange = []float64{floorMin, floorMax}
			}
		case "size_rate":
			if perm == "permanent" || perm == "semi-permanent" {
				sizeMin, sizeMax = extractMinMaxFromChildren(p.Children, btID, 10, 60)
				g.SizeRange = []float64{sizeMin, sizeMax}
			}
		case "operating_hour":
			if perm != "permanent" {
				hMin, hMax := extractMinMaxFromChildren(p.Children, btID, 8, 12)
				openHoursMid = math.Round((hMin + hMax) / 2)
				g.OperatingHours = &openHoursMid
			}
		case "operating_days":
			if perm != "permanent" {
				dMin, dMax := extractMinMaxFromChildren(p.Children, btID, 5, 7)
				opsDaysMid = math.Round((dMin + dMax) / 2)
				g.OperatingDays = &opsDaysMid
			}
		case "event_duration":
			if perm == "temporary" {
				eMin, eMax := extractMinMaxFromChildren(p.Children, btID, 3, 14)
				eventDaysMid = math.Round((eMin + eMax) / 2)
				g.EventDurationDays = &eventDaysMid
			}
		}
	}

	g.Placement = bestPlacementKey
	if g.Placement == "" {
		g.Placement = "indoor"
	}

	floorMid := math.Round((floorMin + floorMax) / 2)
	sizeMid := math.Round((sizeMin + sizeMax) / 2)
	g.EstimatedRange = valuationUsecase.CalculateEstimatedRangeByCycle(
		perm,
		filtered,
		floorMid,
		sizeMid,
		openHoursMid,
		opsDaysMid,
		eventDaysMid,
	)

	return g
}
