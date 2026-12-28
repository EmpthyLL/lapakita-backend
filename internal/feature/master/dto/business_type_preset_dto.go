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

type PresetOption struct {
	Key       string   `json:"key"`
	Label     string   `json:"label"`
	MinRange  *float64 `json:"min_range,omitempty"`
	MaxRange  *float64 `json:"max_range,omitempty"`
	RangeUnit *string  `json:"range_unit,omitempty"`
}

type PermanencePresetGroup struct {
	Permanence     string         `json:"permanence"`
	EstimatedRange ValuationRange `json:"estimated_range"`
	PropertyTypes  []PresetOption `json:"property_types"`
	Placements     []PresetOption `json:"placements"`
	FloorOptions   []PresetOption `json:"floor_options,omitempty"`
	SizeOptions    []PresetOption `json:"size_options,omitempty"`
	OperatingHours []PresetOption `json:"operating_hours,omitempty"`
	OperatingDays  []PresetOption `json:"operating_days,omitempty"`
	EventDurations []PresetOption `json:"event_durations,omitempty"`
	AllowedCycles  []PresetOption `json:"allowed_cycles"`
	Facilities     []PresetOption `json:"facilities"`
	Landmarks      []PresetOption `json:"landmarks"`
}

type BusinessTypeWithPresetsResponse struct {
	ID         string                  `json:"id"`
	Label      string                  `json:"label"`
	GroupName  string                  `json:"group_name"`
	Permanence []PermanencePresetGroup `json:"permanence_presets"`
}
