package usecase

import (
	"context"
	"errors"
	"time"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/stall/dto"
	"lapakita-backend/pkg/api"
	"lapakita-backend/pkg/i18n"

	"github.com/google/uuid"
)

func (u *StallUsecase) Update(ctx context.Context, ownerID uuid.UUID, req dto.UpdateStallRequest) (dto.StallDetailResponse, error) {
	stallID, err := api.DecodeRequest(req.ID)
	if err != nil {
		return dto.StallDetailResponse{}, errors.New(string(i18n.KeyInvalidPayload))
	}
	stall, err := u.StallRepository.FindByID(ctx, stallID)
	if err != nil || stall == nil {
		return dto.StallDetailResponse{}, errors.New("stall not found")
	}
	if stall.StallOwnerID != ownerID {
		return dto.StallDetailResponse{}, errors.New("unauthorized stall update")
	}
	if stall.Detail == nil {
		stall.Detail = &entity.StallDetail{StallID: stall.ID}
	}

	stall.Title = req.Title
	stall.PropertyType = req.PropertyType
	stall.PermanenceType = entity.StallPermanenceType(req.PermanenceType)
	stall.Placement = entity.StallPlacementType(req.Placement)
	stall.SizeSqm = req.SizeSqm
	stall.FloorLevel = req.FloorLevel
	stall.City = req.City
	stall.Province = req.Province
	if req.CountryCode != "" {
		stall.CountryCode = req.CountryCode
	}
	stall.Latitude = req.Latitude
	stall.Longitude = req.Longitude
	stall.AllowedPaymentCycles = req.AllowedPaymentCycles
	stall.EventRate = req.EventRate
	stall.MonthlyRate = req.MonthlyRate
	stall.QuarterlyRate = req.QuarterlyRate
	stall.SemesterlyRate = req.SemesterlyRate
	stall.YearlyRate = req.YearlyRate
	stall.SecurityDeposit = req.SecurityDeposit
	stall.IsPublished = req.IsPublished
	stall.UpdatedAt = time.Now()

	d := stall.Detail
	d.Description = req.Description
	d.LengthMeters = req.LengthMeters
	d.WidthMeters = req.WidthMeters
	d.ElectricityCapacityVA = req.ElectricityCapacityVA
	d.ParentComplexName = req.ParentComplexName
	d.StreetAddress = req.StreetAddress
	d.Suburb = req.Suburb
	d.District = req.District
	if req.Country != "" {
		d.Country = req.Country
	}
	d.PostalCode = req.PostalCode
	d.MapURL = req.MapURL
	d.EmbeddedMapURL = req.EmbeddedMapURL
	d.MinimumLeaseMonths = req.MinimumLeaseMonths
	d.StartDateOptions = req.StartDateOptions
	d.UtilityTerms = req.UtilityTerms
	d.FacilityValues = req.FacilityValues
	d.AllowedBusinessTypeIDs = req.AllowedBusinessTypeIDs
	d.HouseRules = req.HouseRules
	d.EventOperatingDays = req.EventOperatingDays
	normalizeTemporaryOperatingHours(stall.PermanenceType, d.OperatingHours)
	d.UpdatedAt = time.Now()

	if len(req.NearbyLandmarks) > 0 {
		landmarks := make(entity.NearbyLandmarkArray, 0, len(req.NearbyLandmarks))
		for _, lm := range req.NearbyLandmarks {
			landmarks = append(landmarks, entity.NearbyLandmarkItem{Name: lm, DistanceKm: 0.5, CategoryValue: "general"})
		}
		d.NearbyLandmarks = landmarks
	}
	if req.DisplayMedia.MainImage != "" || len(req.DisplayMedia.FacilityImages) > 0 {
		d.DisplayMedia, err = ProcessDisplayMedia(ctx, u.SeaweedFS, req.DisplayMedia)
		if err != nil {
			return dto.StallDetailResponse{}, err
		}
		if d.DisplayMedia.MainImage != "" {
			thumb := d.DisplayMedia.MainImage
			stall.ThumbnailURL = &thumb
		}
	}
	if len(req.LegalDocuments) > 0 {
		d.LegalDocuments, err = ProcessLegalDocs(ctx, u.SeaweedFS, req.LegalDocuments)
		if err != nil {
			return dto.StallDetailResponse{}, err
		}
	}

	if err := u.StallRepository.Update(ctx, stall); err != nil {
		return dto.StallDetailResponse{}, err
	}
	return u.GetByID(ctx, stall.ID)
}
