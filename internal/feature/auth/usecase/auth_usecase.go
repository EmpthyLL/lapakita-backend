package usecase

import (
	"crypto/rand"
	"fmt"
	"math/big"
	"strings"
	"time"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/auth/dto"
	"lapakita-backend/internal/feature/auth/repository"
	"lapakita-backend/pkg/api"
	"lapakita-backend/pkg/jwt"
	"lapakita-backend/pkg/mailer"
	"lapakita-backend/pkg/storage"

	"github.com/redis/go-redis/v9"
)

type AuthUsecase struct {
	Repo       *repository.AuthRepository
	RDB        *redis.Client
	JWTService *jwt.JWTService
	Mailer     *mailer.Mailer
	Seaweed    *storage.SeaweedFSService
}

func NewAuthUsecase(repo *repository.AuthRepository, rdb *redis.Client, jwtService *jwt.JWTService, mailer *mailer.Mailer, seaweed *storage.SeaweedFSService) *AuthUsecase {
	return &AuthUsecase{Repo: repo, RDB: rdb, JWTService: jwtService, Mailer: mailer, Seaweed: seaweed}
}

func GenerateOTP() string {
	n, _ := rand.Int(rand.Reader, big.NewInt(900000))
	return fmt.Sprintf("%06d", n.Int64()+100000)
}

func buildSubscriptionDetail(sub *entity.UserSubscription) dto.SubscriptionDetail {
	if sub == nil {
		return dto.SubscriptionDetail{
			Status:     "inactive",
			PlanSource: "single",
		}
	}

	status := sub.Status
	var startedAtPtr, expiresAtPtr *string

	if sub.StartedAt != nil {
		s := sub.StartedAt.Format(time.RFC3339)
		startedAtPtr = &s
	}
	if sub.ExpiresAt != nil {
		if status == "active" && time.Now().After(*sub.ExpiresAt) {
			status = "expired"
		}
		e := sub.ExpiresAt.Format(time.RFC3339)
		expiresAtPtr = &e
	}

	return dto.SubscriptionDetail{
		Status:     status,
		PlanSource: sub.PlanSource,
		StartedAt:  startedAtPtr,
		ExpiresAt:  expiresAtPtr,
	}
}

func BuildUserPayload(user *entity.User) dto.UserPayload {
	defaultPhone := dto.PhoneNumber{DialCode: user.PhoneNumbers.GetPrimaryDialCode(), Number: user.PhoneNumbers.GetPrimaryNumber()}
	var defaultAvatarPtr *string
	if user.DefaultAvatarURL != nil && *user.DefaultAvatarURL != "" {
		defaultAvatarPtr = user.DefaultAvatarURL
	}

	subByRole := make(map[string]*entity.UserSubscription, len(user.Subscriptions))
	for i := range user.Subscriptions {
		role := strings.TrimSpace(user.Subscriptions[i].RoleType)
		subByRole[role] = &user.Subscriptions[i]
	}

	personas := make(map[string]dto.PersonaDetail)
	for _, phone := range user.PhoneNumbers {
		for _, role := range phone.Roles {
			cleanRole := strings.TrimSpace(role)
			if cleanRole == "" {
				continue
			}
			displayName, avatarURL := "", ""
			if profile, exists := user.RoleProfiles[cleanRole]; exists {
				displayName, avatarURL = profile.DisplayName, profile.AvatarURL
			}
			personas[cleanRole] = dto.PersonaDetail{
				DisplayName:  displayName,
				AvatarURL:    avatarURL,
				Phone:        dto.PhoneNumber{DialCode: phone.DialCode, Number: phone.Number},
				Subscription: buildSubscriptionDetail(subByRole[cleanRole]),
			}
		}
	}

	return dto.UserPayload{
		ID:               api.EncodeResponse(user.ID),
		DefaultName:      user.Name,
		DefaultAvatarURL: defaultAvatarPtr,
		DefaultPhone:     defaultPhone,
		Email:            user.Email,
		IsPasswordSet:    user.PasswordHash != "",
		ActiveRole:       user.ActiveRole,
		Personas:         personas,
	}
}

func BuildAuthResponse(jwtService *jwt.JWTService, user *entity.User) (*dto.AuthResponseData, error) {
	userPayload := BuildUserPayload(user)
	tokenPair, err := jwtService.GenerateTokenPair(jwt.JWTCustomClaims{UserPayload: userPayload})
	if err != nil {
		return nil, err
	}
	userPayload.Token = tokenPair.AccessToken
	return &dto.AuthResponseData{User: userPayload, AccessToken: tokenPair.AccessToken, RefreshToken: tokenPair.RefreshToken}, nil
}
