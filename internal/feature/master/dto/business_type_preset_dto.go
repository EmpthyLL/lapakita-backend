package dto

import "lapakita-backend/pkg/api"

type GetBusinessTypePresetsRequest struct {
	api.BasePaginationRequest
	Search string `form:"search" binding:"omitempty"`
	Group  string `form:"group" binding:"omitempty"`
	Lang   string `form:"lang" binding:"omitempty"`
}

type ValuationRange struct {
	Min float64 `json:"min"`
	Mid float64 `json:"mid"`
	Max float64 `json:"max"`
}

type PresetItem struct {
	Key             string         `json:"key"`
	Label           string         `json:"label"`
	CalculationMode string         `json:"calculation_mode"`
	MinDistanceKm   *float64       `json:"min_distance_km,omitempty"`
	MaxDistanceKm   *float64       `json:"max_distance_km,omitempty"`
	Range           ValuationRange `json:"range"`
}

type PermanencePresetGroup struct {
	Permanence      string         `json:"permanence"`
	Multiplier      ValuationRange `json:"multiplier"`
	DepositRate     ValuationRange `json:"deposit_rate"`
	EstimatedRange  ValuationRange `json:"estimated_range"`
	PropertyTypes   []PresetItem   `json:"property_types"`
	Placements      []PresetItem   `json:"placements"`
	FloorRate       *PresetItem    `json:"floor_rate,omitempty"`
	SizeRate        *PresetItem    `json:"size_rate,omitempty"`
	OperatingHours  []PresetItem   `json:"operating_hours,omitempty"`
	OperatingDays   *PresetItem    `json:"operating_days,omitempty"`
	EventDurations  []PresetItem   `json:"event_durations,omitempty"`
	CycleMultiplier []PresetItem   `json:"cycle_multipliers"`
	Facilities      []PresetItem   `json:"facilities"`
	Landmarks       []PresetItem   `json:"landmarks"`
}

type BusinessTypeWithPresetsResponse struct {
	ID         string                  `json:"id"`
	Label      string                  `json:"label"`
	GroupName  string                  `json:"group_name"`
	Permanence []PermanencePresetGroup `json:"permanence_presets"`
}
