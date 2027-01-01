package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type POSStock struct {
	ID                   uuid.UUID      `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	BusinessID           uuid.UUID      `gorm:"type:uuid;not null;index:idx_pos_stocks_business_id" db:"business_id" json:"business_id"`
	BusinessFrontID      *uuid.UUID     `gorm:"type:uuid;index:idx_pos_stocks_front_id" db:"business_front_id" json:"business_front_id,omitempty"`
	Name                 string         `gorm:"type:varchar(255);not null" db:"name" json:"name"`
	NormalizedName       string         `gorm:"type:varchar(255);not null;default:''" db:"normalized_name" json:"normalized_name"`
	SKU                  *string        `gorm:"type:varchar(64)" db:"sku" json:"sku,omitempty"`
	Unit                 string         `gorm:"type:varchar(32);not null;default:'pcs'" db:"unit" json:"unit"`
	CurrentQuantity      float64        `gorm:"type:numeric(15,3);not null;default:0" db:"current_quantity" json:"current_quantity"`
	LowStockThreshold    float64        `gorm:"type:numeric(15,3);not null;default:5" db:"low_stock_threshold" json:"low_stock_threshold"`
	CostPerUnit          float64        `gorm:"type:numeric(15,4);not null;default:0" db:"cost_per_unit" json:"cost_per_unit"`
	HasShelfLife         bool           `gorm:"type:boolean;not null;default:false" db:"has_shelf_life" json:"has_shelf_life"`
	DefaultShelfLifeDays *int           `gorm:"type:int" db:"default_shelf_life_days" json:"default_shelf_life_days,omitempty"`
	ShelfLifeAlertDays   int            `gorm:"type:int;not null;default:7" db:"shelf_life_alert_days" json:"shelf_life_alert_days"`
	NearestShelfLifeEnd  *time.Time     `gorm:"type:date" db:"nearest_shelf_life_end_date" json:"nearest_shelf_life_end_date,omitempty"`
	CreatedAt            time.Time      `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt            time.Time      `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
	DeletedAt            gorm.DeletedAt `gorm:"index" db:"deleted_at" json:"deleted_at,omitempty"`

	BusinessFront *BusinessFront `gorm:"foreignKey:BusinessFrontID;constraint:OnDelete:CASCADE" json:"business_front,omitempty"`
}

func (POSStock) TableName() string {
	return "pos_stocks"
}

func (s *POSStock) BeforeCreate(tx *gorm.DB) (err error) {
	if s.ID == uuid.Nil {
		s.ID = uuid.New()
	}
	return
}

type POSStockHistory struct {
	ID               uuid.UUID  `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	POSStockID       uuid.UUID  `gorm:"type:uuid;not null;index:idx_pos_stock_histories_stock_id" db:"pos_stock_id" json:"pos_stock_id"`
	BusinessID       uuid.UUID  `gorm:"type:uuid;not null" db:"business_id" json:"business_id"`
	BusinessFrontID  *uuid.UUID `gorm:"type:uuid" db:"business_front_id" json:"business_front_id,omitempty"`
	MovementType     string     `gorm:"type:varchar(32);not null" db:"movement_type" json:"movement_type"`
	QuantityChange   float64    `gorm:"type:numeric(15,3);not null" db:"quantity_change" json:"quantity_change"`
	QuantityBefore   float64    `gorm:"type:numeric(15,3);not null" db:"quantity_before" json:"quantity_before"`
	QuantityAfter    float64    `gorm:"type:numeric(15,3);not null" db:"quantity_after" json:"quantity_after"`
	UnitCostSnapshot *float64   `gorm:"type:numeric(15,4)" db:"unit_cost_snapshot" json:"unit_cost_snapshot,omitempty"`
	BatchCode        *string    `gorm:"type:varchar(64)" db:"batch_code" json:"batch_code,omitempty"`
	ShelfLifeEndDate *time.Time `gorm:"type:date" db:"shelf_life_end_date" json:"shelf_life_end_date,omitempty"`
	ReferenceType    *string    `gorm:"type:varchar(32)" db:"reference_type" json:"reference_type,omitempty"`
	ReferenceID      *uuid.UUID `gorm:"type:uuid" db:"reference_id" json:"reference_id,omitempty"`
	Notes            *string    `gorm:"type:text" db:"notes" json:"notes,omitempty"`
	CreatedByUserID  *uuid.UUID `gorm:"type:uuid" db:"created_by_user_id" json:"created_by_user_id,omitempty"`
	CreatedAt        time.Time  `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
}

func (POSStockHistory) TableName() string {
	return "pos_stock_histories"
}
