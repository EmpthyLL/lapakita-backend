package dto

import "lapakita-backend/pkg/api"

type GetBusinessTypesRequest struct {
	api.BasePaginationRequest
	Search string `form:"search" binding:"omitempty"`
	Group  string `form:"group" binding:"omitempty"`
	Lang   string `form:"lang" binding:"omitempty"`
}

type BusinessTypeResponse struct {
	ID        string `json:"id"`
	Label     string `json:"label"`
	GroupName string `json:"group_name"`
}
