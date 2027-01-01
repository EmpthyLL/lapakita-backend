package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type POSTransaction struct {
	ID               uuid.UUID  `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	BusinessID       uuid.UUID  `gorm:"type:uuid;not null;index:idx_pos_transactions_business_id" db:"business_id" json:"business_id"`
	BusinessFrontID  *uuid.UUID `gorm:"type:uuid;index:idx_pos_transactions_front_id" db:"business_front_id" json:"business_front_id,omitempty"`
	StaffID          *uuid.UUID `gorm:"type:uuid" db:"staff_id" json:"staff_id,omitempty"`
	ReceiptNumber    string     `gorm:"type:varchar(64);uniqueIndex;not null" db:"receipt_number" json:"receipt_number"`
	SubtotalAmount   float64    `gorm:"type:numeric(15,2);not null" db:"subtotal_amount" json:"subtotal_amount"`
	DiscountAmount   float64    `gorm:"type:numeric(15,2);not null;default:0.00" db:"discount_amount" json:"discount_amount"`
	DiscountType     *string    `gorm:"type:varchar(16)" db:"discount_type" json:"discount_type,omitempty"`
	DiscountValue    *float64   `gorm:"type:numeric(15,2)" db:"discount_value" json:"discount_value,omitempty"`
	IsManualDiscount bool       `gorm:"type:boolean;not null;default:false" db:"is_manual_discount" json:"is_manual_discount"`
	DiscountNotes    *string    `gorm:"type:text" db:"discount_notes" json:"discount_notes,omitempty"`
	TotalAmount      float64    `gorm:"type:numeric(15,2);not null" db:"total_amount" json:"total_amount"`
	PaymentMethod    string     `gorm:"type:varchar(32);not null" db:"payment_method" json:"payment_method"`
	Status           string     `gorm:"type:varchar(32);not null;default:'completed'" db:"status" json:"status"`
	Notes            *string    `gorm:"type:text" db:"notes" json:"notes,omitempty"`
	CreatedAt        time.Time  `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt        time.Time  `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`

	BusinessFront *BusinessFront       `gorm:"foreignKey:BusinessFrontID;constraint:OnDelete:SET NULL" json:"business_front,omitempty"`
	Staff         *POSStaffAccount     `gorm:"foreignKey:StaffID;constraint:OnDelete:SET NULL" json:"staff,omitempty"`
	Items         []POSTransactionItem `gorm:"foreignKey:POSTransactionID;constraint:OnDelete:CASCADE" json:"items,omitempty"`
}

func (POSTransaction) TableName() string {
	return "pos_transactions"
}

func (t *POSTransaction) BeforeCreate(tx *gorm.DB) (err error) {
	if t.ID == uuid.Nil {
		t.ID = uuid.New()
	}
	return
}

type POSTransactionItem struct {
	ID               uuid.UUID  `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	POSTransactionID uuid.UUID  `gorm:"type:uuid;not null;index:idx_pos_transaction_items_tx_id" db:"pos_transaction_id" json:"pos_transaction_id"`
	POSItemID        *uuid.UUID `gorm:"type:uuid;index:idx_pos_transaction_items_item_id" db:"pos_item_id" json:"pos_item_id,omitempty"`
	ItemNameSnapshot string     `gorm:"type:varchar(255);not null" db:"item_name_snapshot" json:"item_name_snapshot"`
	Quantity         int        `gorm:"type:int;not null" db:"quantity" json:"quantity"`
	UnitPrice        float64    `gorm:"type:numeric(15,2);not null" db:"unit_price" json:"unit_price"`
	UnitCostSnapshot float64    `gorm:"type:numeric(15,2);not null;default:0.00" db:"unit_cost_snapshot" json:"unit_cost_snapshot"`
	DiscountAmount   float64    `gorm:"type:numeric(15,2);not null;default:0.00" db:"discount_amount" json:"discount_amount"`
	DiscountType     *string    `gorm:"type:varchar(16)" db:"discount_type" json:"discount_type,omitempty"`
	DiscountValue    *float64   `gorm:"type:numeric(15,2)" db:"discount_value" json:"discount_value,omitempty"`
	Subtotal         float64    `gorm:"type:numeric(15,2);not null" db:"subtotal" json:"subtotal"`
	CreatedAt        time.Time  `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
}

func (POSTransactionItem) TableName() string {
	return "pos_transaction_items"
}
