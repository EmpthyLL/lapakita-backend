package entity

import (
	"database/sql/driver"
	"encoding/json"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// PhoneNumberItem mewakili struktur satu item nomor telepon
type PhoneNumberItem struct {
	Label     string   `json:"label"` // e.g. "Nomor Pribadi", "WhatsApp Usaha", "Kontak Darurat"
	DialCode  string   `json:"dial_code"`
	Number    string   `json:"number"`
	IsPrimary bool     `json:"is_primary"`
	Roles     []string `json:"roles"` // e.g. ["venture", "owner"]
}

// PhoneNumbers menampung daftar/array banyak nomor telepon per user
type PhoneNumbers []PhoneNumberItem

func (p PhoneNumbers) Value() (driver.Value, error) {
	if len(p) == 0 {
		return "[]", nil
	}
	return json.Marshal(p)
}

func (p *PhoneNumbers) Scan(value interface{}) error {
	if value == nil {
		*p = PhoneNumbers{}
		return nil
	}
	var bytes []byte
	switch v := value.(type) {
	case []byte:
		bytes = v
	case string:
		bytes = []byte(v)
	default:
		return fmt.Errorf("failed to scan PhoneNumbers: expected []byte or string, got %T", value)
	}
	return json.Unmarshal(bytes, p)
}

// GetPrimaryNumber mengembalikan nomor telepon utama user
func (p PhoneNumbers) GetPrimaryNumber() string {
	for _, num := range p {
		if num.IsPrimary {
			return num.Number
		}
	}
	if len(p) > 0 {
		return p[0].Number
	}
	return ""
}

func (p PhoneNumbers) GetPrimaryDialCode() string {
	for _, num := range p {
		if num.IsPrimary {
			return num.DialCode
		}
	}
	if len(p) > 0 {
		return p[0].DialCode
	}
	return ""
}

func (p PhoneNumbers) GetPrimaryIndex() int {
	for index, num := range p {
		if num.IsPrimary {
			return index
		}
	}
	if len(p) > 0 {
		return 0
	}
	return -1
}

// GetNumberForRole mengembalikan nomor spesifik untuk role/persona tertentu
func (p PhoneNumbers) GetNumberForRole(role string) string {
	for _, num := range p {
		for _, r := range num.Roles {
			if r == role {
				return num.Number
			}
		}
	}
	return p.GetPrimaryNumber()
}

func (p PhoneNumbers) GetDialCodeForRole(role string) string {
	for _, num := range p {
		for _, r := range num.Roles {
			if r == role {
				return num.DialCode
			}
		}
	}
	return p.GetPrimaryDialCode()
}

// SetPrimaryNumber mengubah status primary ke nomor tertentu dan me-reset nomor lainnya
func (p *PhoneNumbers) SetPrimaryNumber(targetNumber string) {
	for i := range *p {
		if (*p)[i].Number == targetNumber {
			(*p)[i].IsPrimary = true
		} else {
			(*p)[i].IsPrimary = false
		}
	}
}

type RoleProfileItem struct {
	AvatarURL   string `json:"avatar_url"`
	DisplayName string `json:"display_name"`
}

type RoleProfiles map[string]RoleProfileItem

func (r RoleProfiles) Value() (driver.Value, error) {
	if len(r) == 0 {
		return "{}", nil
	}
	return json.Marshal(r)
}

func (r *RoleProfiles) Scan(value interface{}) error {
	if value == nil {
		*r = RoleProfiles{}
		return nil
	}
	var bytes []byte
	switch v := value.(type) {
	case []byte:
		bytes = v
	case string:
		bytes = []byte(v)
	default:
		return fmt.Errorf("failed to scan RoleProfiles: expected []byte or string, got %T", value)
	}
	return json.Unmarshal(bytes, r)
}

type User struct {
	ID               uuid.UUID    `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" json:"id"`
	Name             string       `gorm:"type:varchar(255);not null" json:"name"`
	Email            string       `gorm:"type:varchar(255);uniqueIndex;not null" json:"email"`
	PasswordHash     string       `gorm:"type:varchar(255);not null" json:"-"`
	DefaultAvatarURL *string      `gorm:"type:text" json:"default_avatar_url"`
	PhoneNumbers     PhoneNumbers `gorm:"type:jsonb;not null;default:'[]'" json:"phone_numbers"`
	RoleProfiles     RoleProfiles `gorm:"type:jsonb;not null;default:'{}'" json:"role_profiles"`
	ActiveRole       string       `gorm:"type:varchar(32);default:'venture'" json:"active_role"`

	// Anti-spam & lease commitment tracker
	FailedPaymentCount  int        `gorm:"type:int;not null;default:0" json:"failed_payment_count"`
	LastFailedPaymentAt *time.Time `gorm:"type:timestamp with time zone" json:"last_failed_payment_at,omitempty"`
	FlaggedUntil        *time.Time `gorm:"type:timestamp with time zone" json:"flagged_until,omitempty"`

	// Rating summary per persona
	TenantRatingAvg     float64 `gorm:"type:numeric(3,2);not null;default:0.00" json:"tenant_rating_avg"`
	TenantReviewCount   int     `gorm:"type:int;not null;default:0" json:"tenant_review_count"`
	OwnerRatingAvg      float64 `gorm:"type:numeric(3,2);not null;default:0.00" json:"owner_rating_avg"`
	OwnerReviewCount    int     `gorm:"type:int;not null;default:0" json:"owner_review_count"`
	SupplierRatingAvg   float64 `gorm:"type:numeric(3,2);not null;default:0.00" json:"supplier_rating_avg"`
	SupplierReviewCount int     `gorm:"type:int;not null;default:0" json:"supplier_review_count"`

	CreatedAt time.Time `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt time.Time `gorm:"autoUpdateTime" json:"updated_at"`

	IdentityProfile *UserIdentityProfile `gorm:"foreignKey:UserID;constraint:OnDelete:CASCADE" json:"identity_profile,omitempty"`
	PaymentMethod   []PayoutMethod       `gorm:"foreignKey:UserID;constraint:OnDelete:CASCADE" json:"payment_method,omitempty"`
	Businesses      []Business           `gorm:"foreignKey:UserID;constraint:OnDelete:CASCADE" json:"businesses,omitempty"`
	Subscriptions   []UserSubscription   `gorm:"foreignKey:UserID;constraint:OnDelete:CASCADE" json:"subscriptions,omitempty"`
}

func (User) TableName() string {
	return "users"
}

func (u *User) BeforeCreate(tx *gorm.DB) (err error) {
	if u.ID == uuid.Nil {
		u.ID = uuid.New()
	}
	if u.ActiveRole == "" {
		u.ActiveRole = "venture"
	}
	if u.PhoneNumbers == nil {
		u.PhoneNumbers = PhoneNumbers{}
	}
	if u.RoleProfiles == nil {
		u.RoleProfiles = RoleProfiles{}
	}
	return
}

func (p PhoneNumbers) GetPhoneDetailForRole(role string) (int, string, string) {
	for idx, num := range p {
		for _, r := range num.Roles {
			if r == role {
				return idx, num.DialCode, num.Number
			}
		}
	}

	primaryIdx := p.GetPrimaryIndex()
	if primaryIdx >= 0 && primaryIdx < len(p) {
		return primaryIdx, p[primaryIdx].DialCode, p[primaryIdx].Number
	}

	return -1, "", ""
}

func (p *PhoneNumbers) AssignRoleToPhoneNumberIndex(targetIndex int, role string) {
	if targetIndex < 0 || targetIndex >= len(*p) {
		return
	}

	cleanRole := strings.TrimSpace(role)
	if cleanRole == "" {
		return
	}

	for i := range *p {
		if i == targetIndex {
			continue
		}
		var updatedRoles []string
		for _, r := range (*p)[i].Roles {
			if r != cleanRole {
				updatedRoles = append(updatedRoles, r)
			}
		}
		(*p)[i].Roles = updatedRoles
	}

	hasRole := false
	for _, r := range (*p)[targetIndex].Roles {
		if r == cleanRole {
			hasRole = true
			break
		}
	}
	if !hasRole {
		(*p)[targetIndex].Roles = append((*p)[targetIndex].Roles, cleanRole)
	}
}
