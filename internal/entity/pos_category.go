package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type POSCategory struct {
	ID         uuid.UUID      `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	BusinessID uuid.UUID      `gorm:"type:uuid;not null" db:"business_id" json:"business_id"`
	Name       string         `gorm:"type:varchar(255);not null" db:"name" json:"name"`
	CreatedAt  time.Time      `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt  time.Time      `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
	DeletedAt  gorm.DeletedAt `gorm:"index" db:"deleted_at" json:"deleted_at,omitempty"`
}

func (POSCategory) TableName() string {
	return "pos_categories"
}

func (c *POSCategory) BeforeCreate(tx *gorm.DB) (err error) {
	if c.ID == uuid.Nil {
		c.ID = uuid.New()
	}
	return
}
