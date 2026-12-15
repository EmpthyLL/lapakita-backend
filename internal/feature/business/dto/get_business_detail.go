package dto

import (
	"lapakita-backend/internal/entity"

	"github.com/google/uuid"
)

type GetBusinessDetailRequest struct {
	ID     string    `json:"-"`
	UserID uuid.UUID `json:"-"`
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
	PendingOrders          []entity.SupplierOrder
}

type BusinessProfileResponse struct {
	ID               string  `json:"id"`
	Name             string  `json:"name"`
	LogoURL          *string `json:"logo_url,omitempty"`
	BusinessTypeID   string  `json:"business_type_id"`
	BusinessTypeName string  `json:"business_type_name"`
	TotalFronts      int64   `json:"total_fronts"`
	ActiveFronts     int64   `json:"active_fronts"`
	CreatedAt        string  `json:"created_at"`
	UpdatedAt        string  `json:"updated_at"`
}

type OverviewStockItem struct {
	ID                   string  `json:"id"`
	Name                 string  `json:"name"`
	SKU                  *string `json:"sku,omitempty"`
	Unit                 string  `json:"unit"`
	CurrentQuantity      float64 `json:"current_quantity"`
	LowStockThreshold    float64 `json:"low_stock_threshold"`
	FrontName            *string `json:"front_name,omitempty"`
	NearestShelfLifeDate *string `json:"nearest_shelf_life_date,omitempty"`
	DaysUntilExpiry      *int    `json:"days_until_expiry,omitempty"`
}

type OverviewPendingOrderItem struct {
	ID             string  `json:"id"`
	OrderNumber    string  `json:"order_number"`
	Status         string  `json:"status"`
	ShippingStatus string  `json:"shipping_status"`
	TotalAmount    float64 `json:"total_amount"`
	CreatedAt      string  `json:"created_at"`
}

type BusinessOverviewMetrics struct {
	// Ringkasan Angka (Counts & Financials)
	TotalProducts          int64   `json:"total_products"`
	TotalCategories        int64   `json:"total_categories"`
	TotalStocks            int64   `json:"total_stocks"`
	LowStockCount          int64   `json:"low_stock_count"`
	OutOfStockCount        int64   `json:"out_of_stock_count"`
	ExpiredStockCount      int64   `json:"expired_stock_count"`
	ExpiringSoonStockCount int64   `json:"expiring_soon_stock_count"`
	TotalTransactions      int64   `json:"total_transactions"`
	TodayTransactions      int64   `json:"today_transactions"`
	TodayRevenue           float64 `json:"today_revenue"`
	TotalRevenue           float64 `json:"total_revenue"`
	TotalStaff             int64   `json:"total_staff"`
	ActiveStaff            int64   `json:"active_staff"`
	ActiveSupplierOrders   int64   `json:"active_supplier_orders"`

	// Detail List Ringkas (Hanya item pending / butuh aksi)
	LowStocks      []OverviewStockItem        `json:"low_stocks"`
	ExpiringStocks []OverviewStockItem        `json:"expiring_stocks"`
	PendingOrders  []OverviewPendingOrderItem `json:"pending_orders"`
}

type BusinessDetailOverviewResponse struct {
	Profile  BusinessProfileResponse `json:"profile"`
	Overview BusinessOverviewMetrics `json:"overview"`
}
