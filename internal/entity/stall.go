package entity

import (
	"database/sql/driver"
	"encoding/json"
	"fmt"
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type StallPermanenceType string

const (
	StallPermanencePermanent StallPermanenceType = "permanent"
	StallPermanenceSemi      StallPermanenceType = "semi-permanent"
	StallPermanenceTemporary StallPermanenceType = "temporary"
)

type StallPlacementType string

const (
	StallPlacementEnclosed StallPlacementType = "enclosed"
	StallPlacementMixed    StallPlacementType = "mixed"
	StallPlacementOpenAir  StallPlacementType = "open-air"
)

type FacilityImage struct {
	URL string `json:"url"`
}

func (f *FacilityImage) UnmarshalJSON(data []byte) error {
	var url string
	if err := json.Unmarshal(data, &url); err == nil {
		f.URL = url
		return nil
	}
	type facilityImage FacilityImage
	var image facilityImage
	if err := json.Unmarshal(data, &image); err != nil {
		return err
	}
	*f = FacilityImage(image)
	return nil
}

type OperatingHours struct {
	OpeningTime string `json:"opening_time"`
	ClosingTime string `json:"closing_time"`
	Is24Hours   bool   `json:"is_24_hours"`
}

func (o OperatingHours) Value() (driver.Value, error) {
	return json.Marshal(o)
}

func (o *OperatingHours) Scan(value interface{}) error {
	if value == nil {
		return nil
	}
	bytes, ok := value.([]byte)
	if !ok {
		return fmt.Errorf("type assertion to []byte failed")
	}
	return json.Unmarshal(bytes, o)
}

type EventSchedule struct {
	EventName            string `json:"event_name"`
	StartDate            string `json:"start_date"`
	EndDate              string `json:"end_date"`
	RegistrationDeadline string `json:"registration_deadline"`
}

func (e EventSchedule) Value() (driver.Value, error) {
	return json.Marshal(e)
}

func (e *EventSchedule) Scan(value interface{}) error {
	if value == nil {
		return nil
	}
	bytes, ok := value.([]byte)
	if !ok {
		return fmt.Errorf("type assertion to []byte failed")
	}
	return json.Unmarshal(bytes, e)
}

type SlotInfo struct {
	TotalSlots     int `json:"total_slots"`
	AvailableSlots int `json:"available_slots"`
}

func (s SlotInfo) Value() (driver.Value, error) {
	return json.Marshal(s)
}

func (s *SlotInfo) Scan(value interface{}) error {
	if value == nil {
		return nil
	}
	bytes, ok := value.([]byte)
	if !ok {
		return fmt.Errorf("type assertion to []byte failed")
	}
	return json.Unmarshal(bytes, s)
}

type DisplayMedia struct {
	MainImage         string          `json:"mainImage"`
	FacilityImages    []FacilityImage `json:"facilityImages"`
	VirtualTour360URL *string         `json:"virtualTour360Url,omitempty"`
}

func (d DisplayMedia) Value() (driver.Value, error) {
	return json.Marshal(d)
}

func (d *DisplayMedia) Scan(value interface{}) error {
	if value == nil {
		return nil
	}
	bytes, ok := value.([]byte)
	if !ok {
		return fmt.Errorf("type assertion to []byte failed")
	}
	return json.Unmarshal(bytes, d)
}

type NearbyLandmarkItem struct {
	Name          string  `json:"name"`
	DistanceKm    float64 `json:"distanceKm"`
	CategoryValue string  `json:"categoryValue"`
}

type NearbyLandmarkArray []NearbyLandmarkItem

func (n NearbyLandmarkArray) Value() (driver.Value, error) {
	if n == nil {
		return json.Marshal([]NearbyLandmarkItem{})
	}
	return json.Marshal(n)
}

func (n *NearbyLandmarkArray) Scan(value interface{}) error {
	if value == nil {
		*n = NearbyLandmarkArray{}
		return nil
	}
	var bytes []byte
	switch v := value.(type) {
	case []byte:
		bytes = v
	case string:
		bytes = []byte(v)
	default:
		return fmt.Errorf("failed to scan NearbyLandmarkArray: %T", value)
	}
	return json.Unmarshal(bytes, n)
}

type StringArray []string

func (s StringArray) Value() (driver.Value, error) {
	if s == nil {
		return json.Marshal([]string{})
	}
	return json.Marshal(s)
}

func (s *StringArray) Scan(value interface{}) error {
	if value == nil {
		*s = StringArray{}
		return nil
	}
	var bytes []byte
	switch v := value.(type) {
	case []byte:
		bytes = v
	case string:
		bytes = []byte(v)
	default:
		return fmt.Errorf("failed to scan StringArray: %T", value)
	}
	return json.Unmarshal(bytes, s)
}

// Stall adalah tabel utama (ringan untuk list & search)
type Stall struct {
	ID                   uuid.UUID           `gorm:"type:uuid;primaryKey;default:gen_random_uuid()" db:"id" json:"id"`
	StallOwnerID         uuid.UUID           `gorm:"type:uuid;not null" db:"stall_owner_id" json:"stall_owner_id"`
	Title                string              `gorm:"type:varchar(255);not null" db:"title" json:"title"`
	ThumbnailURL         *string             `gorm:"type:text" db:"thumbnail_url" json:"thumbnail_url,omitempty"`
	PropertyType         string              `gorm:"type:varchar(64);not null" db:"property_type" json:"property_type"`
	PermanenceType       StallPermanenceType `gorm:"type:stall_permanence_type;not null;default:'permanent'" db:"permanence_type" json:"permanence_type"`
	Placement            StallPlacementType  `gorm:"type:stall_placement_type;not null;default:'enclosed'" db:"placement" json:"placement"`
	SizeSqm              *float64            `gorm:"type:numeric(8,2)" db:"size_sqm" json:"size_sqm,omitempty"`
	FloorLevel           *int                `gorm:"type:int;default:1" db:"floor_level" json:"floor_level,omitempty"`
	City                 string              `gorm:"type:varchar(128);not null" db:"city" json:"city"`
	Province             string              `gorm:"type:varchar(128);not null" db:"province" json:"province"`
	CountryCode          string              `gorm:"type:varchar(8);default:'ID'" db:"country_code" json:"country_code"`
	Latitude             *float64            `gorm:"type:numeric(10,8)" db:"latitude" json:"latitude,omitempty"`
	Longitude            *float64            `gorm:"type:numeric(11,8)" db:"longitude" json:"longitude,omitempty"`
	AllowedPaymentCycles StringArray         `gorm:"type:jsonb;not null;default:'[\"month\"]'" db:"allowed_payment_cycles" json:"allowed_payment_cycles"`
	EventRate            *float64            `gorm:"type:numeric(15,2)" db:"event_rate" json:"event_rate,omitempty"`
	MonthlyRate          *float64            `gorm:"type:numeric(15,2)" db:"monthly_rate" json:"monthly_rate,omitempty"`
	QuarterlyRate        *float64            `gorm:"type:numeric(15,2)" db:"quarterly_rate" json:"quarterly_rate,omitempty"`
	SemesterlyRate       *float64            `gorm:"type:numeric(15,2)" db:"semesterly_rate" json:"semesterly_rate,omitempty"`
	YearlyRate           *float64            `gorm:"type:numeric(15,2)" db:"yearly_rate" json:"yearly_rate,omitempty"`
	SecurityDeposit      float64             `gorm:"type:numeric(15,2);not null;default:0.00" db:"security_deposit" json:"security_deposit"`
	RatingAvg            float64             `gorm:"type:numeric(3,2);default:0.00" db:"rating_avg" json:"rating_avg"`
	ReviewCount          int                 `gorm:"type:int;default:0" db:"review_count" json:"review_count"`
	IsPublished          bool                `gorm:"type:boolean;default:false" db:"is_published" json:"is_published"`
	CreatedAt            time.Time           `gorm:"autoCreateTime" db:"created_at" json:"created_at"`
	UpdatedAt            time.Time           `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
	DeletedAt            gorm.DeletedAt      `gorm:"index" db:"deleted_at" json:"deleted_at,omitempty"`

	Detail *StallDetail `gorm:"foreignKey:StallID;references:ID;constraint:OnDelete:CASCADE" json:"detail,omitempty"`
	Owner  *User        `gorm:"foreignKey:StallOwnerID;references:ID" json:"owner,omitempty"`
}

func (Stall) TableName() string {
	return "stalls"
}

func (s *Stall) BeforeCreate(tx *gorm.DB) error {
	if s.ID == uuid.Nil {
		s.ID = uuid.New()
	}
	return nil
}

// StallDetail adalah tabel detail 1-to-1 untuk stall_details
type StallDetail struct {
	StallID                uuid.UUID           `gorm:"type:uuid;primaryKey" db:"stall_id" json:"stall_id"`
	Description            *string             `gorm:"type:text" db:"description" json:"description,omitempty"`
	LengthMeters           *float64            `gorm:"type:numeric(6,2)" db:"length_meters" json:"length_meters,omitempty"`
	WidthMeters            *float64            `gorm:"type:numeric(6,2)" db:"width_meters" json:"width_meters,omitempty"`
	ElectricityCapacityVA  *int                `gorm:"type:int;default:1300" db:"electricity_capacity_va" json:"electricity_capacity_va,omitempty"`
	ParentComplexName      *string             `gorm:"type:varchar(255)" db:"parent_complex_name" json:"parent_complex_name,omitempty"`
	OperatingHours         *OperatingHours     `gorm:"type:jsonb" db:"operating_hours" json:"operating_hours,omitempty"`
	EventOperatingDays     StringArray         `gorm:"type:jsonb" db:"event_operating_days" json:"event_operating_days,omitempty"`
	EventSchedule          *EventSchedule      `gorm:"type:jsonb" db:"event_schedule" json:"event_schedule,omitempty"`
	SlotInfo               *SlotInfo           `gorm:"type:jsonb" db:"slot_info" json:"slot_info,omitempty"`
	StreetAddress          string              `gorm:"type:text;not null" db:"street_address" json:"street_address"`
	Suburb                 *string             `gorm:"type:varchar(128)" db:"suburb" json:"suburb,omitempty"`
	District               *string             `gorm:"type:varchar(128)" db:"district" json:"district,omitempty"`
	Country                string              `gorm:"type:varchar(128);not null;default:'Indonesia'" db:"country" json:"country"`
	PostalCode             *string             `gorm:"type:varchar(16)" db:"postal_code" json:"postal_code,omitempty"`
	MapURL                 *string             `gorm:"type:text" db:"map_url" json:"map_url,omitempty"`
	EmbeddedMapURL         *string             `gorm:"type:text" db:"embedded_map_url" json:"embedded_map_url,omitempty"`
	NearbyLandmarks        NearbyLandmarkArray `gorm:"type:jsonb;default:'[]'" db:"nearby_landmarks" json:"nearby_landmarks"`
	MinimumLeaseMonths     *int                `gorm:"type:int" db:"minimum_lease_months" json:"minimum_lease_months,omitempty"`
	StartDateOptions       StringArray         `gorm:"type:jsonb;default:'[]'" db:"start_date_options" json:"start_date_options"`
	UtilityTerms           *string             `gorm:"type:text" db:"utility_terms" json:"utility_terms,omitempty"`
	FacilityValues         StringArray         `gorm:"type:jsonb;default:'[]'" db:"facility_values" json:"facility_values"`
	AllowedBusinessTypeIDs StringArray         `gorm:"type:jsonb;default:'[]'" db:"allowed_business_type_ids" json:"allowed_business_type_ids"`
	HouseRules             StringArray         `gorm:"type:jsonb;default:'[]'" db:"house_rules" json:"house_rules"`
	DisplayMedia           DisplayMedia        `gorm:"type:jsonb;not null" db:"display_media" json:"display_media"`
	LegalDocuments         StringArray         `gorm:"type:jsonb;default:'[]'" db:"legal_documents" json:"legal_documents"`
	FavoritedByUserIDs     StringArray         `gorm:"type:jsonb;default:'[]'" db:"favorited_by_user_ids" json:"favorited_by_user_ids"`
	UpdatedAt              time.Time           `gorm:"autoUpdateTime" db:"updated_at" json:"updated_at"`
}

func (StallDetail) TableName() string {
	return "stall_details"
}
