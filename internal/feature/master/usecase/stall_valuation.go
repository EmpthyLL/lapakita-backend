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

// CalculateEstimatedRange menghitung estimasi harga akhir menggunakan mid_value
// dan tier jarak tengah (1-3 km) untuk landmark, lalu dibulatkan ke kelipatan Rp 10.000.
func (u *ValuationUsecase) CalculateEstimatedRange(perm string, presets []entity.StallValuationPreset) dto.ValuationRange {
	const (
		defaultFloorLevel  = 1.0
		defaultSizeSqm     = 12.0
		defaultOpenHours   = 10.0
		defaultOpsDaysWeek = 6.0
		defaultEventDays   = 7.0
		roundingStep       = 10000.0
	)

	var (
		permMultMin, permMultMid, permMultMax = 1.0, 1.0, 1.0
		propMidSum, propMin, propMax          = 0.0, 0.0, 0.0
		propCount                             = 0
		placeMidSum, placeMin, placeMax       = 0.0, 1.0, 1.0
		placeCount                            = 0
		facilitiesMid                         = 0.0
		landmarksByKey                        = make(map[string][]entity.StallValuationPreset)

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
				permMultMin, permMultMid, permMultMax = p.MinValue, p.MidValue, p.MaxValue
			}
		case "property_type":
			if propCount == 0 || p.MinValue < propMin {
				propMin = p.MinValue
			}
			if propCount == 0 || p.MaxValue > propMax {
				propMax = p.MaxValue
			}
			propMidSum += p.MidValue
			propCount++
		case "placement":
			if placeCount == 0 || p.MinValue < placeMin {
				placeMin = p.MinValue
			}
			if placeCount == 0 || p.MaxValue > placeMax {
				placeMax = p.MaxValue
			}
			placeMidSum += p.MidValue
			placeCount++
		case "facility":
			facilitiesMid += p.MidValue
		case "landmark":
			landmarksByKey[p.PresetKey] = append(landmarksByKey[p.PresetKey], p)
		case "floor_rate":
			if p.ParentID == nil {
				floorRateMid = p.MidValue
			}
		case "size_rate":
			if p.ParentID == nil {
				sizeRateMid = p.MidValue
			}
		case "operating_hour":
			if p.ParentID == nil {
				hourRateMid = p.MidValue
			}
		case "operating_days":
			if p.ParentID == nil {
				daysRateMid = p.MidValue
			}
		case "event_duration":
			if p.ParentID == nil {
				eventRateMid = p.MidValue
			}
		}
	}

	propMid := 0.0
	if propCount > 0 {
		propMid = propMidSum / float64(propCount)
	}
	placeMid := 1.0
	if placeCount > 0 {
		placeMid = placeMidSum / float64(placeCount)
	}

	// Ambil nilai landmark dari tier jarak tengah (1-3 km)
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

	coreMid := propMid + facilitiesMid + landmarksMid
	coreMin := propMin + facilitiesMid*0.8 + landmarksMid*0.8
	coreMax := propMax + facilitiesMid*1.2 + landmarksMid*1.2

	floorMid := defaultFloorLevel * floorRateMid
	sizeMid := defaultSizeSqm * sizeRateMid

	hourMult := 1.0
	if hourRateMid > 0 {
		hourMult = math.Max(0.50, defaultOpenHours*hourRateMid)
	}
	daysMult := 1.0
	if daysRateMid > 0 {
		daysMult = math.Max(0.50, defaultOpsDaysWeek*daysRateMid)
	}
	opsMult := hourMult * daysMult

	eventMult := 1.0
	if eventRateMid > 0 {
		eventMult = 1.0 + (defaultEventDays * eventRateMid)
	}

	var estMin, estMid, estMax float64
	switch perm {
	case "permanent":
		estMin = (coreMin + floorMid + sizeMid) * permMultMin * placeMin
		estMid = (coreMid + floorMid + sizeMid) * permMultMid * placeMid
		estMax = (coreMax + floorMid + sizeMid) * permMultMax * placeMax
	case "semi-permanent":
		estMin = (coreMin + sizeMid) * permMultMin * placeMin * opsMult
		estMid = (coreMid + sizeMid) * permMultMid * placeMid * opsMult
		estMax = (coreMax + sizeMid) * permMultMax * placeMax * opsMult
	case "temporary":
		estMin = coreMin * permMultMin * placeMin * opsMult * eventMult
		estMid = coreMid * permMultMid * placeMid * opsMult * eventMult
		estMax = coreMax * permMultMax * placeMax * opsMult * eventMult
	}

	return dto.ValuationRange{
		Min: roundToNearest(estMin, roundingStep),
		Mid: roundToNearest(estMid, roundingStep),
		Max: roundToNearest(estMax, roundingStep),
	}
}
