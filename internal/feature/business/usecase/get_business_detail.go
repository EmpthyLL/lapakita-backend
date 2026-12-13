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
		if s.BusinessFrontID != nil {
			fid := api.EncodeResponse(*s.BusinessFrontID)
			item.FrontID = &fid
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
		if s.BusinessFrontID != nil {
			fid := api.EncodeResponse(*s.BusinessFrontID)
			item.FrontID = &fid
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

	featuredProducts := make([]dto.OverviewProductItem, 0, len(raw.FeaturedProducts))
	for _, p := range raw.FeaturedProducts {
		prod := dto.OverviewProductItem{
			ID:            api.EncodeResponse(p.ID),
			Name:          p.Name,
			SKU:           p.SKU,
			ItemType:      p.ItemType,
			Price:         p.Price,
			DiscountPrice: p.DiscountPrice,
			IsFavorite:    p.IsFavorite,
			IsBestseller:  p.IsBestseller,
		}
		if p.Category != nil {
			prod.CategoryName = &p.Category.Name
		}
		featuredProducts = append(featuredProducts, prod)
	}

	staffMembers := make([]dto.OverviewStaffItem, 0, len(raw.StaffMembers))
	for _, st := range raw.StaffMembers {
		staffMembers = append(staffMembers, dto.OverviewStaffItem{
			ID:       api.EncodeResponse(st.ID),
			Name:     st.Name,
			RoleName: st.RoleName,
			IsActive: st.IsActive,
		})
	}

	recentTxs := make([]dto.OverviewRecentTransactionItem, 0, len(raw.RecentTransactions))
	for _, tx := range raw.RecentTransactions {
		txItem := dto.OverviewRecentTransactionItem{
			ID:            api.EncodeResponse(tx.ID),
			ReceiptNumber: tx.ReceiptNumber,
			TotalAmount:   tx.TotalAmount,
			PaymentMethod: tx.PaymentMethod,
			Status:        tx.Status,
			CreatedAt:     tx.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
		}
		if tx.BusinessFront != nil {
			txItem.FrontName = &tx.BusinessFront.StoreName
		}
		if tx.Staff != nil {
			txItem.StaffName = &tx.Staff.Name
		}
		recentTxs = append(recentTxs, txItem)
	}

	pendingOrders := make([]dto.OverviewSupplierOrderItem, 0, len(raw.PendingOrders))
	for _, ord := range raw.PendingOrders {
		pendingOrders = append(pendingOrders, dto.OverviewSupplierOrderItem{
			ID:             api.EncodeResponse(ord.ID),
			OrderNumber:    ord.OrderNumber,
			TotalAmount:    ord.TotalAmount,
			Status:         ord.Status,
			ShippingStatus: ord.ShippingStatus,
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
			FeaturedProducts:       featuredProducts,
			StaffMembers:           staffMembers,
			RecentTransactions:     recentTxs,
			PendingOrders:          pendingOrders,
		},
	}, nil
}
