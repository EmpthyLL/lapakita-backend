package usecase

import (
	"math"

	"lapakita-backend/internal/feature/master/dto"
)

type ValuationUsecase struct{}

func NewValuationUsecase() *ValuationUsecase {
	return &ValuationUsecase{}
}

// CalculateEstimatedRange estimates the default range from a permanence group's presets.
// Permanent estimates include floor and size rates; semi-permanent estimates include
// operating multipliers; temporary estimates also include the event-duration multiplier.
func (u *ValuationUsecase) CalculateEstimatedRange(g dto.PermanencePresetGroup) dto.ValuationRange {
	const (
		defaultFloorLevel  = 1.0
		defaultSizeSqm     = 12.0
		defaultOpenHours   = 10.0
		defaultIs24Hours   = false
		defaultOpsDaysWeek = 7.0
		defaultEventDays   = 7.0
	)

	// Core combines property type, all facilities, and only the nearest landmark tier.
	var coreMin, coreMid, coreMax float64
	if len(g.PropertyTypes) > 0 {
		minPT, midPT, maxPT := g.PropertyTypes[0].Range.Min, g.PropertyTypes[0].Range.Mid, g.PropertyTypes[0].Range.Max
		for _, pt := range g.PropertyTypes[1:] {
			if pt.Range.Min < minPT {
				minPT = pt.Range.Min
			}
			midPT += pt.Range.Mid
			if pt.Range.Max > maxPT {
				maxPT = pt.Range.Max
			}
		}
		coreMin += minPT
		coreMid += midPT / float64(len(g.PropertyTypes))
		coreMax += maxPT
	}

	for _, f := range g.Facilities {
		coreMin += f.Range.Min
		coreMid += f.Range.Mid
		coreMax += f.Range.Max
	}
	for _, l := range g.Landmarks {
		if l.MinDistanceKm != nil && *l.MinDistanceKm == 0 {
			coreMin += l.Range.Min
			coreMid += l.Range.Mid
			coreMax += l.Range.Max
		}
	}

	// Use the full min/max placement range and its average midpoint.
	placeMin, placeMid, placeMax := 1.0, 1.0, 1.0
	if len(g.Placements) > 0 {
		placeMin, placeMid, placeMax = g.Placements[0].Range.Min, g.Placements[0].Range.Mid, g.Placements[0].Range.Max
		for _, pl := range g.Placements[1:] {
			if pl.Range.Min < placeMin {
				placeMin = pl.Range.Min
			}
			placeMid += pl.Range.Mid
			if pl.Range.Max > placeMax {
				placeMax = pl.Range.Max
			}
		}
		placeMid /= float64(len(g.Placements))
	}

	// Floor and size adjustments apply only to permanence modes that use them.
	var floorMin, floorMid, floorMax float64
	if g.FloorRate != nil {
		floorMin = defaultFloorLevel * g.FloorRate.Range.Min
		floorMid = defaultFloorLevel * g.FloorRate.Range.Mid
		floorMax = defaultFloorLevel * g.FloorRate.Range.Max
	}

	var sizeMin, sizeMid, sizeMax float64
	if g.SizeRate != nil {
		sizeMin = defaultSizeSqm * g.SizeRate.Range.Min
		sizeMid = defaultSizeSqm * g.SizeRate.Range.Mid
		sizeMax = defaultSizeSqm * g.SizeRate.Range.Max
	}

	opsMult := calculateOpsMultiplier(g.OperatingHours, g.OperatingDays, defaultOpenHours, defaultOpsDaysWeek, defaultIs24Hours)

	var estMin, estMid, estMax float64
	switch g.Permanence {
	case "permanent":
		estMin = (coreMin + floorMin + sizeMin) * g.Multiplier.Min * placeMin
		estMid = (coreMid + floorMid + sizeMid) * g.Multiplier.Mid * placeMid
		estMax = (coreMax + floorMax + sizeMax) * g.Multiplier.Max * placeMax
	case "semi-permanent":
		estMin = (coreMin + sizeMin) * g.Multiplier.Min * placeMin * opsMult.Min
		estMid = (coreMid + sizeMid) * g.Multiplier.Mid * placeMid * opsMult.Mid
		estMax = (coreMax + sizeMax) * g.Multiplier.Max * placeMax * opsMult.Max
	case "temporary":
		durMult := calculateEventDurationMultiplier(g.EventDurations, defaultEventDays)
		estMin = coreMin * g.Multiplier.Min * placeMin * opsMult.Min * durMult.Min
		estMid = coreMid * g.Multiplier.Mid * placeMid * opsMult.Mid * durMult.Mid
		estMax = coreMax * g.Multiplier.Max * placeMax * opsMult.Max * durMult.Max
	}

	return dto.ValuationRange{
		Min: math.Round(estMin),
		Mid: math.Round(estMid),
		Max: math.Round(estMax),
	}
}

func calculateOpsMultiplier(
	operatingHours []dto.PresetItem,
	operatingDays *dto.PresetItem,
	openHoursPerDay float64,
	activeDaysPerWeek float64,
	is24Hours bool,
) dto.ValuationRange {
	hourMap := make(map[string]dto.ValuationRange, len(operatingHours))
	for _, oh := range operatingHours {
		hourMap[oh.Key] = oh.Range
	}

	hourMult := dto.ValuationRange{Min: 1, Mid: 1, Max: 1}
	if is24Hours {
		if r, ok := hourMap["24_hours"]; ok {
			hourMult = r
		}
	} else if perHour, ok := hourMap["per_hour"]; ok {
		hourMult = dto.ValuationRange{
			Min: math.Max(0.50, openHoursPerDay*perHour.Min),
			Mid: math.Max(0.50, openHoursPerDay*perHour.Mid),
			Max: math.Max(0.50, openHoursPerDay*perHour.Max),
		}
	} else {
		var bucketKey string
		switch {
		case openHoursPerDay < 8:
			bucketKey = "short_under_8h"
		case openHoursPerDay <= 12:
			bucketKey = "standard_8_12h"
		default:
			bucketKey = "extended_12_16h"
		}
		if r, ok := hourMap[bucketKey]; ok {
			hourMult = r
		}
	}

	daysMult := dto.ValuationRange{Min: 1, Mid: 1, Max: 1}
	if operatingDays != nil {
		daysMult = dto.ValuationRange{
			Min: activeDaysPerWeek * operatingDays.Range.Min,
			Mid: activeDaysPerWeek * operatingDays.Range.Mid,
			Max: activeDaysPerWeek * operatingDays.Range.Max,
		}
	}

	return dto.ValuationRange{
		Min: hourMult.Min * daysMult.Min,
		Mid: hourMult.Mid * daysMult.Mid,
		Max: hourMult.Max * daysMult.Max,
	}
}

func calculateEventDurationMultiplier(eventDurations []dto.PresetItem, eventDays float64) dto.ValuationRange {
	durMap := make(map[string]dto.ValuationRange, len(eventDurations))
	for _, ed := range eventDurations {
		durMap[ed.Key] = ed.Range
	}

	defaultRange := dto.ValuationRange{Min: 1, Mid: 1, Max: 1}
	if eventDays <= 30 {
		var bucketKey string
		switch {
		case eventDays <= 3:
			bucketKey = "1_to_3_days"
		case eventDays <= 7:
			bucketKey = "4_to_7_days"
		case eventDays <= 14:
			bucketKey = "8_to_14_days"
		default:
			bucketKey = "15_to_30_days"
		}
		if r, ok := durMap[bucketKey]; ok {
			return r
		}
		return defaultRange
	}

	base, hasBase := durMap["15_to_30_days"]
	perDay, hasPerDay := durMap["over_30_days_per_day"]
	if !hasBase {
		return defaultRange
	}
	if !hasPerDay {
		return base
	}
	extraDays := eventDays - 30
	return dto.ValuationRange{
		Min: base.Min + (extraDays * perDay.Min),
		Mid: base.Mid + (extraDays * perDay.Mid),
		Max: base.Max + (extraDays * perDay.Max),
	}
}
