package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type POSItem struct {
	ID                     uuid.UUID      `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	BusinessID             uuid.UUID      `gorm:"type:uuid;not null;index:idx_pos_items_business_id" db:"business_id" json:"business_id"`
	CategoryID             *uuid.UUID     `gorm:"type:uuid" db:"category_id" json:"category_id,omitempty"`
	Name                   string         `gorm:"type:varchar(255);not null" db:"name" json:"name"`
	SKU                    *string        `gorm:"type:varchar(64)" db:"sku" json:"sku,omitempty"`
	ItemType               string         `gorm:"type:varchar(32);not null;default:'product'" db:"item_type" json:"item_type"`
	Price                  float64        `gorm:"type:numeric(15,2);not null" db:"price" json:"price"`
	DiscountPrice          *float64       `gorm:"type:numeric(15,2)" db:"discount_price" json:"discount_price,omitempty"`
	CostPrice              float64        `gorm:"type:numeric(15,2);default:0.00" db:"cost_price" json:"cost_price"`
	ProfitRangeMode        string         `gorm:"type:varchar(16);not null;default:'percent'" db:"profit_range_mode" json:"profit_range_mode"`
	MinProfitValue         *float64       `gorm:"type:numeric(15,2)" db:"min_profit_value" json:"min_profit_value,omitempty"`
	MaxProfitValue         *float64       `gorm:"type:numeric(15,2)" db:"max_profit_value" json:"max_profit_value,omitempty"`
	IsDiscountActive       bool           `gorm:"type:boolean;not null;default:false" db:"is_discount_active" json:"is_discount_active"`
	DiscountType           *string        `gorm:"type:varchar(16)" db:"discount_type" json:"discount_type,omitempty"`
	DiscountValue          *float64       `gorm:"type:numeric(15,2)" db:"discount_value" json:"discount_value,omitempty"`
	DiscountStartAt        *time.Time     `gorm:"type:timestamp with time zone" db:"discount_start_at" json:"discount_start_at,omitempty"`
	DiscountEndAt          *time.Time     `gorm:"type:timestamp with time zone" db:"discount_end_at" json:"discount_end_at,omitempty"`
	DiscountMinTransaction *float64       `gorm:"type:numeric(15,2)" db:"discount_min_transaction" json:"discount_min_transaction,omitempty"`
	DiscountMaxAmount      *float64       `gorm:"type:numeric(15,2)" db:"discount_max_amount" json:"discount_max_amount,omitempty"`
	TrackStock             bool           `gorm:"type:boolean;default:true" db:"track_stock" json:"track_stock"`
	IsFavorite             bool           `gorm:"type:boolean;default:false" db:"is_favorite" json:"is_favorite"`
	IsBestseller           bool           `gorm:"type:boolean;default:false" db:"is_bestseller" json:"is_bestseller"`
	ImageURL               *string        `gorm:"type:text" db:"image_url" json:"image_url,omitempty"`
	CreatedAt              time.Time      `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt              time.Time      `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
	DeletedAt              gorm.DeletedAt `gorm:"index" db:"deleted_at" json:"deleted_at,omitempty"`

	Category *POSCategory   `gorm:"foreignKey:CategoryID;constraint:OnDelete:SET NULL" json:"category,omitempty"`
	Stocks   []POSItemStock `gorm:"foreignKey:POSItemID;constraint:OnDelete:CASCADE" json:"stocks,omitempty"`
}

func (POSItem) TableName() string {
	return "pos_items"
}

func (i *POSItem) BeforeCreate(tx *gorm.DB) (err error) {
	if i.ID == uuid.Nil {
		i.ID = uuid.New()
	}
	return
}

type POSItemStock struct {
	ID               uuid.UUID `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	POSItemID        uuid.UUID `gorm:"type:uuid;not null;index:idx_pos_item_stocks_item_id" db:"pos_item_id" json:"pos_item_id"`
	POSStockID       uuid.UUID `gorm:"type:uuid;not null;index:idx_pos_item_stocks_stock_id" db:"pos_stock_id" json:"pos_stock_id"`
	QuantityRequired float64   `gorm:"type:numeric(15,3);not null;default:1" db:"quantity_required" json:"quantity_required"`

	Stock *POSStock `gorm:"foreignKey:POSStockID;constraint:OnDelete:RESTRICT" json:"stock,omitempty"`
}

func (POSItemStock) TableName() string {
	return "pos_item_stocks"
}
