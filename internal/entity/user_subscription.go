package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type UserSubscription struct {
	ID                       uuid.UUID  `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" json:"id"`
	UserID                   uuid.UUID  `gorm:"type:uuid;not null;uniqueIndex:idx_user_role_sub" json:"user_id"`
	RoleType                 string     `gorm:"type:varchar(32);not null;uniqueIndex:idx_user_role_sub" json:"role_type"` // 'venture', 'owner', 'supplier'
	Status                   string     `gorm:"type:varchar(32);not null;default:'inactive'" json:"status"`               // 'active', 'inactive', 'expired'
	PlanSource               string     `gorm:"type:varchar(32);not null;default:'single'" json:"plan_source"`            // 'single', 'bundle'
	StartedAt                *time.Time `gorm:"type:timestamp with time zone" json:"started_at"`
	ExpiresAt                *time.Time `gorm:"type:timestamp with time zone" json:"expires_at"`
	LastPaymentTransactionID *uuid.UUID `gorm:"type:uuid" json:"last_payment_transaction_id,omitempty"`
	CreatedAt                time.Time  `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt                time.Time  `gorm:"autoUpdateTime" json:"updated_at"`
}

func (UserSubscription) TableName() string {
	return "user_subscriptions"
}

func (s *UserSubscription) BeforeCreate(tx *gorm.DB) (err error) {
	if s.ID == uuid.Nil {
		s.ID = uuid.New()
	}
	if s.Status == "" {
		s.Status = "inactive"
	}
	if s.PlanSource == "" {
		s.PlanSource = "single"
	}
	return
}
