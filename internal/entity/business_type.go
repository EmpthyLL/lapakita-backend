package entity

import (
	"database/sql/driver"
	"encoding/json"
	"fmt"
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// I18nText menampung teks multi-bahasa (e.g. English & Indonesian)
type I18nText struct {
	EN string `json:"en"`
	ID string `json:"id"`
}

func (i I18nText) Value() (driver.Value, error) {
	return json.Marshal(i)
}

func (i *I18nText) Scan(value interface{}) error {
	if value == nil {
		*i = I18nText{}
		return nil
	}
	var bytes []byte
	switch v := value.(type) {
	case []byte:
		bytes = v
	case string:
		bytes = []byte(v)
	default:
		return fmt.Errorf("failed to scan I18nText: %T", value)
	}
	return json.Unmarshal(bytes, i)
}

type BusinessType struct {
	ID            uuid.UUID      `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	LabelLang     I18nText       `gorm:"type:jsonb;not null;default:'{\"en\": \"\", \"id\": \"\"}'" db:"label_lang" json:"label_lang"`
	GroupNameLang I18nText       `gorm:"type:jsonb;not null;default:'{\"en\": \"\", \"id\": \"\"}'" db:"group_name_lang" json:"group_name_lang"`
	CreatedAt     time.Time      `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt     time.Time      `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
	DeletedAt     gorm.DeletedAt `gorm:"index" db:"deleted_at" json:"deleted_at,omitempty"`
}

func (BusinessType) TableName() string {
	return "business_types"
}

func (b *BusinessType) BeforeCreate(tx *gorm.DB) (err error) {
	if b.ID == uuid.Nil {
		b.ID = uuid.New()
	}
	return
}
