package usecase

import (
	"math"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/master/dto"
)

type ValuationUsecase struct{}

func NewValuationUsecase() *ValuationUsecase {
	return &ValuationUsecase{}
}

func roundToNearest(val, step float64) float64 {
	if step <= 0 {
		return math.Round(val)
	}
	return math.Round(val/step) * step
}

func (u *ValuationUsecase) CalculateEstimatedRangeByCycle(
	perm string,
	presets []entity.StallValuationPreset,
	floorMid float64,
	sizeMid float64,
	openHours float64,
	opsDays float64,
	eventDays float64,
) map[string]dto.MinMaxRange {
	const roundingStep = 10000.0

	var (
		permMultMin, permMultMax = 1.0, 1.0
		propMin, propMax         = 0.0, 0.0
		propCount                = 0
		placeMin, placeMax       = 1.0, 1.0
		placeCount               = 0
		facilitiesMid            = 0.0
		landmarksByKey           = make(map[string][]entity.StallValuationPreset)
		cycleMults               = make(map[string]entity.StallValuationPreset)

		floorRateMid = 0.0
		sizeRateMid  = 0.0
		hourRateMid  = 0.0
		daysRateMid  = 0.0
		eventRateMid = 0.0
	)

	for _, p := range presets {
		switch p.PresetCategory {
		case "permanence":
			if p.PresetKey == perm {
				permMultMin, permMultMax = p.MinValue, p.MaxValue
			}
		case "property_type":
			if propCount == 0 || p.MinValue < propMin {
				propMin = p.MinValue
			}
			if propCount == 0 || p.MaxValue > propMax {
				propMax = p.MaxValue
			}
			propCount++
		case "placement":
			if placeCount == 0 || p.MinValue < placeMin {
				placeMin = p.MinValue
			}
			if placeCount == 0 || p.MaxValue > placeMax {
				placeMax = p.MaxValue
			}
			placeCount++
		case "facility":
			facilitiesMid += p.MidValue
		case "landmark":
			landmarksByKey[p.PresetKey] = append(landmarksByKey[p.PresetKey], p)
		case "cycle_multiplier":
			cycleMults[p.PresetKey] = p
		case "floor_rate":
			floorRateMid = p.MidValue
		case "size_rate":
			sizeRateMid = p.MidValue
		case "operating_hour":
			hourRateMid = p.MidValue
		case "operating_days":
			daysRateMid = p.MidValue
		case "event_duration":
			eventRateMid = p.MidValue
		}
	}

	// Ambil tier tengah (1-3 km) untuk landmark
	landmarksMid := 0.0
	for _, tiers := range landmarksByKey {
		picked := false
		for _, t := range tiers {
			if t.MinRange != nil && t.MaxRange != nil && *t.MinRange == 1 && *t.MaxRange == 3 {
				landmarksMid += t.MidValue
				picked = true
				break
			}
		}
		if !picked && len(tiers) > 0 {
			landmarksMid += tiers[len(tiers)/2].MidValue
		}
	}

	coreMin := propMin + (facilitiesMid+landmarksMid)*0.85
	coreMax := propMax + (facilitiesMid+landmarksMid)*1.15

	floorAdd := floorMid * floorRateMid
	sizeAdd := sizeMid * sizeRateMid

	hourMult := 1.0
	if hourRateMid > 0 && openHours > 0 {
		hourMult = math.Max(0.50, openHours*hourRateMid)
	}
	daysMult := 1.0
	if daysRateMid > 0 && opsDays > 0 {
		daysMult = math.Max(0.50, opsDays*daysRateMid)
	}
	opsMult := hourMult * daysMult

	eventMult := 1.0
	if eventRateMid > 0 && eventDays > 0 {
		eventMult = 1.0 + (eventDays * eventRateMid)
	}

	var baseMin, baseMax float64
	switch perm {
	case "permanent":
		baseMin = (coreMin + floorAdd + sizeAdd) * permMultMin * placeMin
		baseMax = (coreMax + floorAdd + sizeAdd) * permMultMax * placeMax
	case "semi-permanent":
		baseMin = (coreMin + sizeAdd) * permMultMin * placeMin * opsMult
		baseMax = (coreMax + sizeAdd) * permMultMax * placeMax * opsMult
	case "temporary":
		baseMin = coreMin * permMultMin * placeMin * opsMult * eventMult
		baseMax = coreMax * permMultMax * placeMax * opsMult * eventMult
	}

	allowed := []string{"month", "quarter", "semester", "year"}
	if perm == "temporary" {
		allowed = []string{"event"}
	}

	result := make(map[string]dto.MinMaxRange, len(allowed))
	for _, cycle := range allowed {
		cMin, cMax := 1.0, 1.0
		if cm, ok := cycleMults[cycle]; ok {
			cMin, cMax = cm.MinValue, cm.MaxValue
		}
		result[cycle] = dto.MinMaxRange{
			Min: roundToNearest(baseMin*cMin, roundingStep),
			Max: roundToNearest(baseMax*cMax, roundingStep),
		}
	}
	return result
}
