package entity

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type StallValuationPreset struct {
	ID                        uuid.UUID              `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	ParentID                  *uuid.UUID             `gorm:"type:uuid;index" db:"parent_id" json:"parent_id,omitempty"`
	Children                  []StallValuationPreset `gorm:"foreignKey:ParentID" json:"children,omitempty"`
	PresetCategory            string                 `gorm:"type:varchar(32);not null" db:"preset_category" json:"preset_category"`
	PresetKey                 string                 `gorm:"type:varchar(64);not null" db:"preset_key" json:"preset_key"`
	Label                     string                 `gorm:"type:varchar(255);not null" db:"label" json:"label"`
	ApplicablePermanenceTypes StringArray            `gorm:"type:jsonb;not null;default:'[\"permanent\",\"semi-permanent\",\"temporary\"]'" db:"applicable_permanence_types" json:"applicable_permanence_types"`
	MinRange                  *float64               `gorm:"type:numeric(10,2)" db:"min_range" json:"min_range,omitempty"`
	MaxRange                  *float64               `gorm:"type:numeric(10,2)" db:"max_range" json:"max_range,omitempty"`
	RangeUnit                 *string                `gorm:"type:varchar(24)" db:"range_unit" json:"range_unit,omitempty"`
	CalculationMode           string                 `gorm:"type:varchar(16);not null;default:'flat'" db:"calculation_mode" json:"calculation_mode"`
	MinValue                  float64                `gorm:"type:numeric(15,2);not null;default:0.00" db:"min_value" json:"min_value"`
	MidValue                  float64                `gorm:"type:numeric(15,2);not null;default:0.00" db:"mid_value" json:"mid_value"`
	MaxValue                  float64                `gorm:"type:numeric(15,2);not null;default:0.00" db:"max_value" json:"max_value"`
	ApplicableBusinessTypeIDs StringArray            `gorm:"type:jsonb;not null;default:'[]'" db:"applicable_business_type_ids" json:"applicable_business_type_ids"`
	IsActive                  bool                   `gorm:"type:boolean;default:true" db:"is_active" json:"is_active"`
	CreatedAt                 time.Time              `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt                 time.Time              `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
}

func (StallValuationPreset) TableName() string {
	return "stall_valuation_presets"
}

func (s *StallValuationPreset) BeforeCreate(tx *gorm.DB) (err error) {
	if s.ID == uuid.Nil {
		s.ID = uuid.New()
	}
	return
}
