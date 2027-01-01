package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type SupplierOrder struct {
	ID                     uuid.UUID      `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	VentureUserID          uuid.UUID      `gorm:"type:uuid;not null;index:idx_supplier_orders_venture_user_id" db:"venture_user_id" json:"venture_user_id"`
	BusinessID             uuid.UUID      `gorm:"type:uuid;not null" db:"business_id" json:"business_id"`
	SupplierUserID         uuid.UUID      `gorm:"type:uuid;not null;index:idx_supplier_orders_supplier_user_id" db:"supplier_user_id" json:"supplier_user_id"`
	OrderNumber            string         `gorm:"type:varchar(64);uniqueIndex;not null" db:"order_number" json:"order_number"`
	SubtotalAmount         float64        `gorm:"type:numeric(15,2);not null" db:"subtotal_amount" json:"subtotal_amount"`
	DiscountAmount         float64        `gorm:"type:numeric(15,2);not null;default:0.00" db:"discount_amount" json:"discount_amount"`
	ShippingFee            float64        `gorm:"type:numeric(15,2);not null;default:0.00" db:"shipping_fee" json:"shipping_fee"`
	TotalAmount            float64        `gorm:"type:numeric(15,2);not null" db:"total_amount" json:"total_amount"`
	ShippingProvider       *string        `gorm:"type:varchar(64)" db:"shipping_provider" json:"shipping_provider,omitempty"`
	CourierCompany         *string        `gorm:"type:varchar(32)" db:"courier_company" json:"courier_company,omitempty"`
	CourierType            *string        `gorm:"type:varchar(32)" db:"courier_type" json:"courier_type,omitempty"`
	TrackingNumber         *string        `gorm:"type:varchar(128);index:idx_supplier_orders_tracking" db:"tracking_number" json:"tracking_number,omitempty"`
	ShippingStatus         string         `gorm:"type:varchar(32);default:'pending'" db:"shipping_status" json:"shipping_status"`
	Status                 string         `gorm:"type:varchar(32);default:'pending'" db:"status" json:"status"`
	DigitalDeliveryNoteURL *string        `gorm:"type:text" db:"digital_delivery_note_url" json:"digital_delivery_note_url,omitempty"`
	CreatedAt              time.Time      `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt              time.Time      `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
	DeletedAt              gorm.DeletedAt `gorm:"index" db:"deleted_at" json:"deleted_at,omitempty"`

	Items []SupplierOrderItem `gorm:"foreignKey:SupplierOrderID;constraint:OnDelete:CASCADE" json:"items,omitempty"`
}

func (SupplierOrder) TableName() string {
	return "supplier_orders"
}

type SupplierOrderItem struct {
	ID                uuid.UUID  `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	SupplierOrderID   uuid.UUID  `gorm:"type:uuid;not null;index:idx_supplier_order_items_order_id" db:"supplier_order_id" json:"supplier_order_id"`
	SupplierCatalogID *uuid.UUID `gorm:"type:uuid;index:idx_supplier_order_items_catalog_id" db:"supplier_catalog_id" json:"supplier_catalog_id,omitempty"`
	ItemNameSnapshot  string     `gorm:"type:varchar(255);not null" db:"item_name_snapshot" json:"item_name_snapshot"`
	UnitTypeSnapshot  string     `gorm:"type:varchar(32);not null" db:"unit_type_snapshot" json:"unit_type_snapshot"`
	Quantity          int        `gorm:"type:int;not null" db:"quantity" json:"quantity"`
	UnitPrice         float64    `gorm:"type:numeric(15,2);not null" db:"unit_price" json:"unit_price"`
	DiscountAmount    float64    `gorm:"type:numeric(15,2);not null;default:0.00" db:"discount_amount" json:"discount_amount"`
	Subtotal          float64    `gorm:"type:numeric(15,2);not null" db:"subtotal" json:"subtotal"`
	CreatedAt         time.Time  `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
}

func (SupplierOrderItem) TableName() string {
	return "supplier_order_items"
}
