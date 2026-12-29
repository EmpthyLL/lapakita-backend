package dto

import "lapakita-backend/pkg/api"

type SearchStallRequest struct {
	api.BasePaginationRequest

	// General & Location
	Location       string   `form:"location"`
	PermanenceType string   `form:"permanenceType"` // "permanent" | "semi-permanent" | "temporary"
	Landmarks      []string `form:"landmarks"`      // cukup nama/kategori landmark, tanpa radius
	PropertyType   []string `form:"propertyType"`
	Placement      string   `form:"placement"`
	BusinessType   string   `form:"businessType"`
	Facilities     []string `form:"facilities"`

	// Pricing
	RentRange    [2]float64 `form:"rentRange"`
	DepositRange [2]float64 `form:"depositRange"`
	PaymentCycle string     `form:"paymentCycle"`

	// Space (Permanent & Semi-Permanent)
	SizeRange       [2]float64 `form:"sizeRange"`
	FloorCountRange [2]int     `form:"floorCountRange"`

	// Lease Rules (Permanent & Semi-Permanent)
	StartDate      string `form:"startDate"`
	MinLeasePeriod string `form:"minLeasePeriod"`

	// Operating Schedule - Counts (minimal, bukan exact)
	OperatingDaysCount  *int     `form:"operatingDaysCount"`  // minimal hari operasi per minggu (misal: >= 2)
	OperatingHoursCount *float64 `form:"operatingHoursCount"` // minimal jam operasi per hari (misal: >= 6)

	// Operating Schedule - Specifics (Semi-Permanent & Temporary)
	OperatingDays []string `form:"operatingDays"` // hari spesifik (misal: ["fri","sun"])
	OpeningTime   string   `form:"openingTime"`   // jam mulai ("HH:MM")
	ClosingTime   string   `form:"closingTime"`   // jam tutup ("HH:MM")
	Is24Hours     *bool    `form:"is24Hours"`     // buka 24 jam

	// Event Meta (Temporary)
	EventDurationDays    *int   `form:"eventDurationDays"`
	MinDaysBeforeEvent   *int   `form:"minDaysBeforeEvent"`
	RegistrationDeadline string `form:"registrationDeadline"`

	SortBy string `form:"sortBy"`
}

type StallLocationSummary struct {
	Area        string `json:"area"`
	City        string `json:"city"`
	CountryCode string `json:"countryCode"`
}

type BaseStallResponse struct {
	ID                     string               `json:"id"`
	Title                  string               `json:"title"`
	ImageURL               string               `json:"imageUrl"`
	Location               StallLocationSummary `json:"location"`
	PropertyType           string               `json:"propertyType"`
	Placement              string               `json:"placement"`
	CheapestPriceFormatted string               `json:"cheapestPriceFormatted"`
	CheapestPricePeriod    string               `json:"cheapestPricePeriod"`
	SecurityDeposit        float64              `json:"securityDeposit"`
	AllowedPaymentCycles   []string             `json:"allowedPaymentCycles,omitempty"`
	Rating                 float64              `json:"rating"`
	ReviewCount            int                  `json:"reviewCount"`
}

type StallSpace struct {
	SizeSqm    float64 `json:"sizeSqm"`
	FloorCount int     `json:"floorCount"`
}

type StallLeaseSummary struct {
	MinimumLeaseMonths int      `json:"minimumLeaseMonths"`
	StartDateOptions   []string `json:"startDateOptions"`
}

type StallOperatingHours struct {
	Open               string   `json:"open"`
	Close              string   `json:"close"`
	Is24Hours          bool     `json:"is24Hours"`
	OperatingDays      []string `json:"operatingDays"`
	OperatingDaysCount int      `json:"operatingDaysCount"`
}

type StallEventSummary struct {
	StartDate                string `json:"startDate"`
	EndDate                  string `json:"endDate"`
	DurationDays             int    `json:"durationDays"`
	DaysUntilEventStart      int    `json:"daysUntilEventStart"`
	RegistrationDeadline     string `json:"registrationDeadline"`
	RegistrationDeadlineDays int    `json:"registrationDeadlineDays"`
	TotalSlots               int    `json:"totalSlots"`
	AvailableSlots           int    `json:"availableSlots"`
}

type PermanentStallResponse struct {
	BaseStallResponse
	PermanenceType string            `json:"permanenceType"` // "permanent"
	Space          StallSpace        `json:"space"`
	Lease          StallLeaseSummary `json:"lease"`
}

type SemiPermanentStallResponse struct {
	BaseStallResponse
	PermanenceType string              `json:"permanenceType"` // "semi-permanent"
	SizeSqm        float64             `json:"sizeSqm"`
	Lease          StallLeaseSummary   `json:"lease"`
	OperatingHours StallOperatingHours `json:"operatingHours"`
}

type TemporaryStallResponse struct {
	BaseStallResponse
	PermanenceType string              `json:"permanenceType"` // "temporary"
	OperatingHours StallOperatingHours `json:"operatingHours"`
	Event          StallEventSummary   `json:"event"`
}
