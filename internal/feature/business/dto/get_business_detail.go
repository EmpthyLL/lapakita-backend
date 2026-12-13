package dto

import "github.com/google/uuid"

type GetBusinessDetailRequest struct {
	ID     string    `json:"-"`
	UserID uuid.UUID `json:"-"`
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
	FrontID              *string `json:"front_id,omitempty"`
	FrontName            *string `json:"front_name,omitempty"`
	NearestShelfLifeDate *string `json:"nearest_shelf_life_date,omitempty"`
	DaysUntilExpiry      *int    `json:"days_until_expiry,omitempty"`
}

type OverviewProductItem struct {
	ID            string   `json:"id"`
	Name          string   `json:"name"`
	SKU           *string  `json:"sku,omitempty"`
	ItemType      string   `json:"item_type"`
	Price         float64  `json:"price"`
	DiscountPrice *float64 `json:"discount_price,omitempty"`
	CategoryName  *string  `json:"category_name,omitempty"`
	IsFavorite    bool     `json:"is_favorite"`
	IsBestseller  bool     `json:"is_bestseller"`
}

type OverviewStaffItem struct {
	ID       string `json:"id"`
	Name     string `json:"name"`
	RoleName string `json:"role_name"`
	IsActive bool   `json:"is_active"`
}

type OverviewRecentTransactionItem struct {
	ID            string  `json:"id"`
	ReceiptNumber string  `json:"receipt_number"`
	TotalAmount   float64 `json:"total_amount"`
	PaymentMethod string  `json:"payment_method"`
	Status        string  `json:"status"`
	FrontName     *string `json:"front_name,omitempty"`
	StaffName     *string `json:"staff_name,omitempty"`
	CreatedAt     string  `json:"created_at"`
}

type OverviewSupplierOrderItem struct {
	ID             string  `json:"id"`
	OrderNumber    string  `json:"order_number"`
	TotalAmount    float64 `json:"total_amount"`
	Status         string  `json:"status"`
	ShippingStatus string  `json:"shipping_status"`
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

	// Detail List (Item-item spesifik untuk kartu aksi cepat di dashboard)
	LowStocks          []OverviewStockItem             `json:"low_stocks"`
	ExpiringStocks     []OverviewStockItem             `json:"expiring_stocks"`
	FeaturedProducts   []OverviewProductItem           `json:"featured_products"`
	StaffMembers       []OverviewStaffItem             `json:"staff_members"`
	RecentTransactions []OverviewRecentTransactionItem `json:"recent_transactions"`
	PendingOrders      []OverviewSupplierOrderItem     `json:"pending_orders"`
}

type BusinessDetailOverviewResponse struct {
	Profile  BusinessProfileResponse `json:"profile"`
	Overview BusinessOverviewMetrics `json:"overview"`
}
