package dto

import "lapakita-backend/pkg/api"

type GetBusinessTypePresetsRequest struct {
	api.BasePaginationRequest
	Search string `form:"search" binding:"omitempty"`
	Group  string `form:"group" binding:"omitempty"`
	Lang   string `form:"lang" binding:"omitempty"`
}

type MinMaxRange struct {
	Min float64 `json:"min"`
	Max float64 `json:"max"`
}

type PermanencePresetGroup struct {
	Permanence        string                 `json:"permanence"`
	EstimatedRange    map[string]MinMaxRange `json:"estimated_range"`
	DepositRange      map[string]MinMaxRange `json:"deposit_range"`
	PropertyTypes     []string               `json:"property_types"`
	Placement         string                 `json:"placement"`
	SizeRange         []float64              `json:"size_range,omitempty"`
	FloorRange        []float64              `json:"floor_range,omitempty"`
	OperatingHours    *float64               `json:"operating_hours,omitempty"`
	OperatingDays     *float64               `json:"operating_days,omitempty"`
	EventDurationDays *float64               `json:"event_duration_days,omitempty"`
	Facilities        []string               `json:"facilities"`
	Landmarks         []string               `json:"landmarks"`
}

type BusinessTypeWithPresetsResponse struct {
	ID         string                  `json:"id"`
	Label      string                  `json:"label"`
	GroupName  string                  `json:"group_name"`
	Permanence []PermanencePresetGroup `json:"permanence_presets"`
}
