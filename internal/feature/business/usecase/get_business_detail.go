package usecase

import (
	"context"
	"errors"
	"time"

	"lapakita-backend/internal/feature/business/dto"
	"lapakita-backend/pkg/api"
)

func (u *BusinessUsecase) GetDetail(ctx context.Context, req dto.GetBusinessDetailRequest, lang string) (*dto.BusinessDetailOverviewResponse, error) {
	businessUUID, err := api.DecodeRequest(req.ID)
	if err != nil {
		return nil, api.ErrInvalidID
	}

	raw, err := u.businessRepo.GetDetailWithOverview(ctx, businessUUID, req.UserID)
	if err != nil {
		return nil, err
	}
	if raw == nil || raw.Business == nil {
		return nil, errors.New("business not found")
	}

	b := raw.Business
	var btName string
	if b.BusinessType != nil {
		btName = b.BusinessType.LabelLang.ID
		if lang == "en" {
			btName = b.BusinessType.LabelLang.EN
		}
	}

	now := time.Now().Truncate(24 * time.Hour)

	lowStocks := make([]dto.OverviewStockItem, 0, len(raw.LowStocks))
	for _, s := range raw.LowStocks {
		item := dto.OverviewStockItem{
			ID:                api.EncodeResponse(s.ID),
			Name:              s.Name,
			SKU:               s.SKU,
			Unit:              s.Unit,
			CurrentQuantity:   s.CurrentQuantity,
			LowStockThreshold: s.LowStockThreshold,
		}
		if s.BusinessFront != nil {
			item.FrontName = &s.BusinessFront.StoreName
		}
		lowStocks = append(lowStocks, item)
	}

	expiringStocks := make([]dto.OverviewStockItem, 0, len(raw.ExpiringStocks))
	for _, s := range raw.ExpiringStocks {
		item := dto.OverviewStockItem{
			ID:                api.EncodeResponse(s.ID),
			Name:              s.Name,
			SKU:               s.SKU,
			Unit:              s.Unit,
			CurrentQuantity:   s.CurrentQuantity,
			LowStockThreshold: s.LowStockThreshold,
		}
		if s.BusinessFront != nil {
			item.FrontName = &s.BusinessFront.StoreName
		}
		if s.NearestShelfLifeEnd != nil {
			dateStr := s.NearestShelfLifeEnd.Format("2006-01-02")
			item.NearestShelfLifeDate = &dateStr
			days := int(s.NearestShelfLifeEnd.Truncate(24*time.Hour).Sub(now).Hours() / 24)
			item.DaysUntilExpiry = &days
		}
		expiringStocks = append(expiringStocks, item)
	}

	pendingOrders := make([]dto.OverviewPendingOrderItem, 0, len(raw.PendingOrders))
	for _, ord := range raw.PendingOrders {
		pendingOrders = append(pendingOrders, dto.OverviewPendingOrderItem{
			ID:             api.EncodeResponse(ord.ID),
			OrderNumber:    ord.OrderNumber,
			Status:         ord.Status,
			ShippingStatus: ord.ShippingStatus,
			TotalAmount:    ord.TotalAmount,
			CreatedAt:      ord.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
		})
	}

	return &dto.BusinessDetailOverviewResponse{
		Profile: dto.BusinessProfileResponse{
			ID:               api.EncodeResponse(b.ID),
			Name:             b.Name,
			LogoURL:          b.LogoURL,
			BusinessTypeID:   api.EncodeResponse(b.BusinessTypeID),
			BusinessTypeName: btName,
			TotalFronts:      raw.TotalFronts,
			ActiveFronts:     raw.ActiveFronts,
			CreatedAt:        b.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
			UpdatedAt:        b.UpdatedAt.Format("2006-01-02T15:04:05Z07:00"),
		},
		Overview: dto.BusinessOverviewMetrics{
			TotalProducts:          raw.TotalProducts,
			TotalCategories:        raw.TotalCategories,
			TotalStocks:            raw.TotalStocks,
			LowStockCount:          raw.LowStockCount,
			OutOfStockCount:        raw.OutOfStockCount,
			ExpiredStockCount:      raw.ExpiredStockCount,
			ExpiringSoonStockCount: raw.ExpiringSoonStockCount,
			TotalTransactions:      raw.TotalTransactions,
			TodayTransactions:      raw.TodayTransactions,
			TodayRevenue:           raw.TodayRevenue,
			TotalRevenue:           raw.TotalRevenue,
			TotalStaff:             raw.TotalStaff,
			ActiveStaff:            raw.ActiveStaff,
			ActiveSupplierOrders:   raw.ActiveSupplierOrders,
			LowStocks:              lowStocks,
			ExpiringStocks:         expiringStocks,
			PendingOrders:          pendingOrders,
		},
	}, nil
}
