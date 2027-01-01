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

	roots, err := u.Repo.GetActiveValuationPresets(ctx)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	permRootMap := make(map[string]entity.StallValuationPreset)
	var allLandmarks []entity.StallValuationPreset
	for _, r := range roots {
		switch r.PresetCategory {
		case "permanence":
			permRootMap[r.PresetKey] = r
		case "landmark":
			allLandmarks = append(allLandmarks, r)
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
		permGroups := make([]dto.PermanencePresetGroup, 0, len(permanenceOrder))
		for _, perm := range permanenceOrder {
			if permRoot, ok := permRootMap[perm]; ok {
				permGroups = append(permGroups, buildPermanenceGroup3Level(permRoot, allLandmarks, btID, u.ValuationUsecase))
			}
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

// extractRangeFromChildren mengambil min dari child terkecil dan max dari child terbesar
// yang applicable untuk btID. Jika hanya 1 child cocok, min dan max sama-sama dari child itu.
func extractRangeFromChildren(children []entity.StallValuationPreset, btID string) (float64, float64, bool) {
	found := false
	var minVal, maxVal float64

	for _, ch := range children {
		if len(ch.ApplicableBusinessTypeIDs) == 0 || !containsStr(ch.ApplicableBusinessTypeIDs, btID) {
			continue
		}

		chMin := 0.0
		if ch.MinRange != nil {
			chMin = *ch.MinRange
		} else if ch.MaxRange != nil {
			chMin = *ch.MaxRange
		}

		chMax := chMin
		if ch.MaxRange != nil {
			chMax = *ch.MaxRange
		}

		if !found {
			minVal = chMin
			maxVal = chMax
			found = true
			continue
		}

		if chMin < minVal {
			minVal = chMin
		}
		if chMax > maxVal {
			maxVal = chMax
		}
	}

	return minVal, maxVal, found
}

func extractOperatingHourRange(children []entity.StallValuationPreset, btID, permanence string) (float64, float64, bool) {
	if permanence != "temporary" {
		return extractRangeFromChildren(children, btID)
	}

	filtered := make([]entity.StallValuationPreset, 0, len(children))
	for _, child := range children {
		if child.MinRange != nil && child.MaxRange != nil &&
			*child.MinRange == 24 && *child.MaxRange == 24 {
			continue
		}
		filtered = append(filtered, child)
	}
	return extractRangeFromChildren(filtered, btID)
}

func buildPermanenceGroup3Level(
	permRoot entity.StallValuationPreset,
	allLandmarks []entity.StallValuationPreset,
	btID string,
	valuationUsecase *ValuationUsecase,
) dto.PermanencePresetGroup {
	perm := permRoot.PresetKey
	g := dto.PermanencePresetGroup{
		Permanence:    perm,
		PropertyTypes: make([]string, 0),
		Facilities:    make([]string, 0),
		Landmarks:     make([]string, 0),
	}

	calcNodes := make([]entity.StallValuationPreset, 0, len(permRoot.Children)+1)
	calcNodes = append(calcNodes, permRoot)

	bestPlacementKey := ""
	bestPlacementMid := -1.0

	var depositMinRate, depositMaxRate float64
	hasDepositRate := false

	floorMin, floorMax := 1.0, 1.0
	sizeMin, sizeMax := 10.0, 30.0
	openHoursMid := 10.0
	opsDaysMid := 6.0
	eventDaysMid := 7.0

	for _, child := range permRoot.Children {
		isApplicable := len(child.ApplicableBusinessTypeIDs) == 0 || containsStr(child.ApplicableBusinessTypeIDs, btID)

		switch child.PresetCategory {
		case "property_type":
			if isApplicable {
				g.PropertyTypes = append(g.PropertyTypes, child.PresetKey)
				calcNodes = append(calcNodes, child)
			}
		case "placement":
			if isApplicable {
				calcNodes = append(calcNodes, child)
				if child.MidValue > bestPlacementMid {
					bestPlacementMid = child.MidValue
					bestPlacementKey = child.PresetKey
				}
			}
		case "facility":
			if isApplicable {
				g.Facilities = append(g.Facilities, child.PresetKey)
				calcNodes = append(calcNodes, child)
			}
		case "cycle_multiplier":
			if isApplicable {
				calcNodes = append(calcNodes, child)
			}
		case "deposit_rate":
			if isApplicable {
				calcNodes = append(calcNodes, child)
				depositMinRate = child.MinValue
				depositMaxRate = child.MaxValue
				hasDepositRate = true
			}
		case "floor_rate":
			calcNodes = append(calcNodes, child)
			if minR, maxR, ok := extractRangeFromChildren(child.Children, btID); ok {
				floorMin, floorMax = minR, maxR
				g.FloorRange = []float64{minR, maxR}
			}
		case "size_rate":
			calcNodes = append(calcNodes, child)
			if minR, maxR, ok := extractRangeFromChildren(child.Children, btID); ok {
				sizeMin, sizeMax = minR, maxR
				g.SizeRange = []float64{minR, maxR}
			}
		case "operating_hour":
			calcNodes = append(calcNodes, child)
			if minR, maxR, ok := extractOperatingHourRange(child.Children, btID, perm); ok {
				openHoursMid = math.Round((minR + maxR) / 2)
				g.OperatingHours = &openHoursMid
			}
		case "operating_days":
			calcNodes = append(calcNodes, child)
			if minR, maxR, ok := extractRangeFromChildren(child.Children, btID); ok {
				opsDaysMid = math.Round((minR + maxR) / 2)
				g.OperatingDays = &opsDaysMid
			}
		case "event_duration":
			calcNodes = append(calcNodes, child)
			if minR, maxR, ok := extractRangeFromChildren(child.Children, btID); ok {
				eventDaysMid = math.Round((minR + maxR) / 2)
				g.EventDurationDays = &eventDaysMid
			}
		}
	}

	seenLandmarks := make(map[string]bool)
	for _, lm := range allLandmarks {
		if containsStr(lm.ApplicableBusinessTypeIDs, btID) {
			calcNodes = append(calcNodes, lm)
			if !seenLandmarks[lm.PresetKey] {
				seenLandmarks[lm.PresetKey] = true
				g.Landmarks = append(g.Landmarks, lm.PresetKey)
			}
		}
	}

	g.Placement = bestPlacementKey
	if g.Placement == "" {
		g.Placement = "enclosed"
	}

	floorMid := math.Round((floorMin + floorMax) / 2)
	sizeMid := math.Round((sizeMin + sizeMax) / 2)
	g.EstimatedRange = valuationUsecase.CalculateEstimatedRangeByCycle(
		perm,
		calcNodes,
		floorMid,
		sizeMid,
		openHoursMid,
		opsDaysMid,
		eventDaysMid,
	)

	g.DepositRange = make(map[string]dto.MinMaxRange, len(g.EstimatedRange))
	if hasDepositRate {
		for cycle, rentRange := range g.EstimatedRange {
			g.DepositRange[cycle] = dto.MinMaxRange{
				Min: math.Round((rentRange.Min*depositMinRate)/10000) * 10000,
				Max: math.Round((rentRange.Max*depositMaxRate)/10000) * 10000,
			}
		}
	}

	return g
}
