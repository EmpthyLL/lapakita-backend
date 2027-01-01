package dto

type SubscriptionDetail struct {
	Status     string  `json:"status"`      // "active", "inactive", "expired"
	PlanSource string  `json:"plan_source"` // "single" | "bundle"
	StartedAt  *string `json:"started_at"`
	ExpiresAt  *string `json:"expires_at"`
}

type PersonaDetail struct {
	DisplayName  string             `json:"display_name"`
	AvatarURL    string             `json:"avatar_url"`
	Phone        PhoneNumber        `json:"phone"`
	Subscription SubscriptionDetail `json:"subscription"`
}

type UserPayload struct {
	ID               string                   `json:"id"`
	DefaultName      string                   `json:"default_name"`
	DefaultAvatarURL *string                  `json:"default_avatar_url"`
	DefaultPhone     PhoneNumber              `json:"default_phone"`
	Email            string                   `json:"email"`
	IsPasswordSet    bool                     `json:"is_password_set"`
	ActiveRole       string                   `json:"active_role"`
	Personas         map[string]PersonaDetail `json:"personas"`
	Token            string                   `json:"token"`
}

type PhoneNumber struct {
	DialCode string `json:"dial_code"`
	Number   string `json:"number"`
}

type PhonePayload struct {
	DialCode  string   `json:"dial_code"`
	Number    string   `json:"number"`
	IsPrimary bool     `json:"is_primary"`
	Roles     []string `json:"roles"`
}

type AuthResponseData struct {
	User         UserPayload `json:"user"`
	AccessToken  string      `json:"access_token"`
	RefreshToken string      `json:"refresh_token"`
}
