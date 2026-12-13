package repository

import (
	"context"
	"errors"
	"strings"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/business/dto"
	"lapakita-backend/pkg/api"
	"lapakita-backend/pkg/database"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type BusinessRepository struct {
	db *gorm.DB
}

func NewBusinessRepository(db *gorm.DB) *BusinessRepository {
	return &BusinessRepository{db: db}
}

func (r *BusinessRepository) Create(ctx context.Context, business *entity.Business) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		return tx.Create(business).Error
	})
}

func (r *BusinessRepository) FindByID(ctx context.Context, id uuid.UUID) (*entity.Business, error) {
	var business entity.Business
	err := r.db.WithContext(ctx).Where("deleted_at IS NULL").First(&business, "id = ?", id).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	return &business, err
}

func (r *BusinessRepository) List(ctx context.Context, req dto.ListBusinessRequest) ([]entity.Business, map[uuid.UUID]int64, api.PaginationMeta, error) {
	var businesses []entity.Business
	var meta api.PaginationMeta

	query := r.db.WithContext(ctx).Model(&entity.Business{}).
		Preload("BusinessType").
		Preload("Fronts", func(db *gorm.DB) *gorm.DB {
			rankedSubquery := `
				SELECT * FROM (
					SELECT *,
						ROW_NUMBER() OVER (
							PARTITION BY business_id
							ORDER BY
								CASE platform
									WHEN 'offline_stall' THEN 1
									WHEN 'website' THEN 2
									ELSE 3
								END ASC,
								created_at ASC
						) AS rn
					FROM business_fronts
					WHERE deleted_at IS NULL
				) ranked
				WHERE ranked.rn <= 5
			`
			return db.Table("(" + rankedSubquery + ") AS business_fronts").
				Order("CASE platform WHEN 'offline_stall' THEN 1 WHEN 'website' THEN 2 ELSE 3 END ASC, created_at ASC")
		}).
		Where("deleted_at IS NULL AND user_id = ?", req.UserID)

	if req.BusinessTypeID != nil {
		query = query.Where("business_type_id = ?", *req.BusinessTypeID)
	}

	if search := strings.TrimSpace(req.Search); search != "" {
		query = query.Where("LOWER(name) LIKE ?", "%"+strings.ToLower(search)+"%")
	}

	err := database.AutoPaginate(
		query,
		req.BasePaginationRequest,
		"businesses",
		&businesses,
		&meta,
		"created_at DESC",
	)
	if err != nil {
		return nil, nil, api.PaginationMeta{}, err
	}

	// Hitung total fronts per bisnis dalam 1 query agar frontend tahu jumlah aslinya
	frontCounts := make(map[uuid.UUID]int64, len(businesses))
	if len(businesses) > 0 {
		businessIDs := make([]uuid.UUID, 0, len(businesses))
		for _, b := range businesses {
			businessIDs = append(businessIDs, b.ID)
		}

		type countResult struct {
			BusinessID uuid.UUID
			Total      int64
		}
		var results []countResult
		_ = r.db.WithContext(ctx).
			Model(&entity.BusinessFront{}).
			Select("business_id, COUNT(*) AS total").
			Where("business_id IN ? AND deleted_at IS NULL", businessIDs).
			Group("business_id").
			Scan(&results).Error

		for _, res := range results {
			frontCounts[res.BusinessID] = res.Total
		}
	}

	return businesses, frontCounts, meta, nil
}

func (r *BusinessRepository) Update(ctx context.Context, business *entity.Business) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		return tx.Save(business).Error
	})
}

func (r *BusinessRepository) Delete(ctx context.Context, id uuid.UUID) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		return tx.Model(&entity.Business{}).Where("id = ?", id).Update("deleted_at", gorm.Expr("NOW()")).Error
	})
}

// =============================================================================
// BUSINESS FRONTS REPOSITORY METHODS
// =============================================================================

func (r *BusinessRepository) CreateFront(ctx context.Context, front *entity.BusinessFront) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		return tx.Create(front).Error
	})
}

func (r *BusinessRepository) FindFrontsByBusinessID(
	ctx context.Context,
	businessID uuid.UUID,
	req dto.GetBusinessFrontsRequest,
) ([]entity.BusinessFront, api.PaginationMeta, error) {
	var fronts []entity.BusinessFront
	var meta api.PaginationMeta

	query := r.db.WithContext(ctx).Model(&entity.BusinessFront{}).
		Where("business_id = ? AND deleted_at IS NULL", businessID)

	if platform := strings.TrimSpace(req.Platform); platform != "" {
		query = query.Where("platform = ?", platform)
	}

	if search := strings.TrimSpace(req.Search); search != "" {
		query = query.Where("LOWER(store_name) LIKE ?", "%"+strings.ToLower(search)+"%")
	}

	err := database.AutoPaginate(
		query,
		req.BasePaginationRequest,
		"business_fronts",
		&fronts,
		&meta,
		"CASE platform WHEN 'offline_stall' THEN 1 WHEN 'website' THEN 2 ELSE 3 END ASC, created_at ASC",
	)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	return fronts, meta, nil
}

func (r *BusinessRepository) FindFrontByID(ctx context.Context, frontID uuid.UUID) (*entity.BusinessFront, error) {
	var front entity.BusinessFront
	err := r.db.WithContext(ctx).
		Where("id = ? AND deleted_at IS NULL", frontID).
		First(&front).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	return &front, err
}

func (r *BusinessRepository) UpdateFront(ctx context.Context, front *entity.BusinessFront) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		return tx.Save(front).Error
	})
}

func (r *BusinessRepository) DeleteFront(ctx context.Context, frontID uuid.UUID) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		return tx.Model(&entity.BusinessFront{}).
			Where("id = ?", frontID).
			Update("deleted_at", gorm.Expr("NOW()")).Error
	})
}

type BusinessOverviewData struct {
	Business               *entity.Business
	TotalFronts            int64
	ActiveFronts           int64
	TotalProducts          int64
	TotalCategories        int64
	TotalStocks            int64
	LowStockCount          int64
	OutOfStockCount        int64
	ExpiredStockCount      int64
	ExpiringSoonStockCount int64
	TotalTransactions      int64
	TodayTransactions      int64
	TodayRevenue           float64
	TotalRevenue           float64
	TotalStaff             int64
	ActiveStaff            int64
	ActiveSupplierOrders   int64
	LowStocks              []entity.POSStock
	ExpiringStocks         []entity.POSStock
	FeaturedProducts       []entity.POSItem
	StaffMembers           []entity.POSStaffAccount
	RecentTransactions     []entity.POSTransaction
	PendingOrders          []entity.SupplierOrder
}

func (r *BusinessRepository) GetDetailWithOverview(ctx context.Context, businessID uuid.UUID, userID uuid.UUID) (*BusinessOverviewData, error) {
	var business entity.Business
	err := r.db.WithContext(ctx).
		Preload("BusinessType").
		Where("id = ? AND user_id = ? AND deleted_at IS NULL", businessID, userID).
		First(&business).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}

	data := &BusinessOverviewData{
		Business: &business,
	}

	// 1. Counts Fronts
	r.db.WithContext(ctx).Model(&entity.BusinessFront{}).
		Where("business_id = ? AND deleted_at IS NULL", businessID).
		Count(&data.TotalFronts)
	r.db.WithContext(ctx).Model(&entity.BusinessFront{}).
		Where("business_id = ? AND is_active = TRUE AND deleted_at IS NULL", businessID).
		Count(&data.ActiveFronts)

	// 2. Counts Products & Categories
	r.db.WithContext(ctx).Model(&entity.POSItem{}).
		Where("business_id = ? AND deleted_at IS NULL", businessID).
		Count(&data.TotalProducts)
	r.db.WithContext(ctx).Model(&entity.POSCategory{}).
		Where("business_id = ? AND deleted_at IS NULL", businessID).
		Count(&data.TotalCategories)

	// 3. Counts Stocks (Total, Low Stock, Out of Stock, Expired, Expiring Soon)
	r.db.WithContext(ctx).Model(&entity.POSStock{}).
		Where("business_id = ? AND deleted_at IS NULL", businessID).
		Count(&data.TotalStocks)

	r.db.WithContext(ctx).Model(&entity.POSStock{}).
		Where("business_id = ? AND deleted_at IS NULL AND current_quantity <= low_stock_threshold", businessID).
		Count(&data.LowStockCount)

	r.db.WithContext(ctx).Model(&entity.POSStock{}).
		Where("business_id = ? AND deleted_at IS NULL AND current_quantity <= 0", businessID).
		Count(&data.OutOfStockCount)

	r.db.WithContext(ctx).Model(&entity.POSStock{}).
		Where("business_id = ? AND deleted_at IS NULL AND has_shelf_life = TRUE AND nearest_shelf_life_end_date IS NOT NULL AND nearest_shelf_life_end_date < CURRENT_DATE", businessID).
		Count(&data.ExpiredStockCount)

	r.db.WithContext(ctx).Model(&entity.POSStock{}).
		Where("business_id = ? AND deleted_at IS NULL AND has_shelf_life = TRUE AND nearest_shelf_life_end_date IS NOT NULL AND nearest_shelf_life_end_date >= CURRENT_DATE AND nearest_shelf_life_end_date <= (CURRENT_DATE + (shelf_life_alert_days || ' days')::interval)", businessID).
		Count(&data.ExpiringSoonStockCount)

	// 4. Counts & Revenue Transactions
	r.db.WithContext(ctx).Model(&entity.POSTransaction{}).
		Where("business_id = ? AND status = 'completed'", businessID).
		Count(&data.TotalTransactions)

	r.db.WithContext(ctx).Model(&entity.POSTransaction{}).
		Where("business_id = ? AND status = 'completed' AND DATE(created_at) = CURRENT_DATE", businessID).
		Count(&data.TodayTransactions)

	r.db.WithContext(ctx).Model(&entity.POSTransaction{}).
		Select("COALESCE(SUM(total_amount), 0)").
		Where("business_id = ? AND status = 'completed'", businessID).
		Scan(&data.TotalRevenue)

	r.db.WithContext(ctx).Model(&entity.POSTransaction{}).
		Select("COALESCE(SUM(total_amount), 0)").
		Where("business_id = ? AND status = 'completed' AND DATE(created_at) = CURRENT_DATE", businessID).
		Scan(&data.TodayRevenue)

	// 5. Counts Staff
	r.db.WithContext(ctx).Model(&entity.POSStaffAccount{}).
		Where("business_id = ?", businessID).
		Count(&data.TotalStaff)
	r.db.WithContext(ctx).Model(&entity.POSStaffAccount{}).
		Where("business_id = ? AND is_active = TRUE", businessID).
		Count(&data.ActiveStaff)

	// 6. Active Supplier B2B Orders
	r.db.WithContext(ctx).Model(&entity.SupplierOrder{}).
		Where("business_id = ? AND status IN ('pending', 'paid', 'processing', 'shipped') AND deleted_at IS NULL", businessID).
		Count(&data.ActiveSupplierOrders)

	// ── DETAIL LISTS (Top 5 masing-masing agar payload tetap ringan) ───────────
	r.db.WithContext(ctx).
		Preload("BusinessFront").
		Where("business_id = ? AND deleted_at IS NULL AND current_quantity <= low_stock_threshold", businessID).
		Order("current_quantity ASC").
		Limit(5).
		Find(&data.LowStocks)

	r.db.WithContext(ctx).
		Preload("BusinessFront").
		Where("business_id = ? AND deleted_at IS NULL AND has_shelf_life = TRUE AND nearest_shelf_life_end_date IS NOT NULL AND nearest_shelf_life_end_date <= (CURRENT_DATE + (shelf_life_alert_days || ' days')::interval)", businessID).
		Order("nearest_shelf_life_end_date ASC").
		Limit(5).
		Find(&data.ExpiringStocks)

	r.db.WithContext(ctx).
		Preload("Category").
		Where("business_id = ? AND deleted_at IS NULL", businessID).
		Order("is_bestseller DESC, is_favorite DESC, created_at DESC").
		Limit(5).
		Find(&data.FeaturedProducts)

	r.db.WithContext(ctx).
		Where("business_id = ?", businessID).
		Order("is_active DESC, created_at ASC").
		Limit(10).
		Find(&data.StaffMembers)

	r.db.WithContext(ctx).
		Preload("BusinessFront").
		Preload("Staff").
		Where("business_id = ?", businessID).
		Order("created_at DESC").
		Limit(5).
		Find(&data.RecentTransactions)

	r.db.WithContext(ctx).
		Where("business_id = ? AND status IN ('pending', 'paid', 'processing', 'shipped') AND deleted_at IS NULL", businessID).
		Order("created_at DESC").
		Limit(5).
		Find(&data.PendingOrders)

	return data, nil
}
