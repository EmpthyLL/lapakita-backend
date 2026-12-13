package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type POSStaffAccount struct {
	ID               uuid.UUID   `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	BusinessID       uuid.UUID   `gorm:"type:uuid;not null;index:idx_pos_staff_business_id" db:"business_id" json:"business_id"`
	Name             string      `gorm:"type:varchar(255);not null" db:"name" json:"name"`
	PinCodeHash      string      `gorm:"type:varchar(255);not null" db:"pin_code_hash" json:"-"`
	RoleName         string      `gorm:"type:varchar(100);not null;default:'Cashier'" db:"role_name" json:"role_name"`
	Permissions      StringArray `gorm:"type:jsonb;not null;default:'[]'" db:"permissions" json:"permissions"`
	AssignedFrontIDs StringArray `gorm:"type:jsonb;not null;default:'[]'" db:"assigned_front_ids" json:"assigned_front_ids"`
	IsActive         bool        `gorm:"type:boolean;default:true" db:"is_active" json:"is_active"`
	CreatedAt        time.Time   `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt        time.Time   `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`

	Business *Business `gorm:"foreignKey:BusinessID;constraint:OnDelete:CASCADE" json:"business,omitempty"`
}

func (POSStaffAccount) TableName() string {
	return "pos_staff_accounts"
}

func (s *POSStaffAccount) BeforeCreate(tx *gorm.DB) (err error) {
	if s.ID == uuid.Nil {
		s.ID = uuid.New()
	}
	return
}
