package usecase

import (
	"context"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/stall/dto"

	"github.com/google/uuid"
)

func (u *StallUsecase) Create(ctx context.Context, ownerID uuid.UUID, req dto.CreateStallRequest) (dto.StallDetailResponse, error) {
	displayMedia, err := ProcessDisplayMedia(ctx, u.SeaweedFS, req.DisplayMedia)
	if err != nil {
		return dto.StallDetailResponse{}, err
	}
	legalDocs, err := ProcessLegalDocs(ctx, u.SeaweedFS, req.LegalDocuments)
	if err != nil {
		return dto.StallDetailResponse{}, err
	}

	var opHours *entity.OperatingHours
	if req.OperatingHours != nil {
		opHours = &entity.OperatingHours{
			OpeningTime: req.OperatingHours.OpeningTime,
			ClosingTime: req.OperatingHours.ClosingTime,
			Is24Hours:   req.OperatingHours.Is24Hours,
		}
		normalizeTemporaryOperatingHours(entity.StallPermanenceType(req.PermanenceType), opHours)
	}
	var eventSched *entity.EventSchedule
	if req.EventSchedule != nil {
		eventSched = &entity.EventSchedule{
			EventName:            req.EventSchedule.EventName,
			StartDate:            req.EventSchedule.StartDate,
			EndDate:              req.EventSchedule.EndDate,
			RegistrationDeadline: req.EventSchedule.RegistrationDeadline,
		}
	}
	var slotInf *entity.SlotInfo
	if req.SlotInfo != nil {
		slotInf = &entity.SlotInfo{
			TotalSlots:     req.SlotInfo.TotalSlots,
			AvailableSlots: req.SlotInfo.AvailableSlots,
		}
	}

	country := req.Country
	if country == "" {
		country = "Indonesia"
	}
	countryCode := req.CountryCode
	if countryCode == "" {
		countryCode = "ID"
	}

	var thumbPtr *string
	if displayMedia.MainImage != "" {
		thumb := displayMedia.MainImage
		thumbPtr = &thumb
	}

	detail := &entity.StallDetail{
		Description:            req.Description,
		LengthMeters:           req.LengthMeters,
		WidthMeters:            req.WidthMeters,
		ElectricityCapacityVA:  req.ElectricityCapacityVA,
		ParentComplexName:      req.ParentComplexName,
		OperatingHours:         opHours,
		EventOperatingDays:     req.EventOperatingDays,
		EventSchedule:          eventSched,
		SlotInfo:               slotInf,
		StreetAddress:          req.StreetAddress,
		Suburb:                 req.Suburb,
		District:               req.District,
		Country:                country,
		PostalCode:             req.PostalCode,
		MapURL:                 req.MapURL,
		EmbeddedMapURL:         req.EmbeddedMapURL,
		MinimumLeaseMonths:     req.MinimumLeaseMonths,
		StartDateOptions:       req.StartDateOptions,
		UtilityTerms:           req.UtilityTerms,
		FacilityValues:         req.FacilityValues,
		AllowedBusinessTypeIDs: req.AllowedBusinessTypeIDs,
		HouseRules:             req.HouseRules,
		DisplayMedia:           displayMedia,
		LegalDocuments:         legalDocs,
	}

	if len(req.NearbyLandmarks) > 0 {
		landmarks := make(entity.NearbyLandmarkArray, 0, len(req.NearbyLandmarks))
		for _, lm := range req.NearbyLandmarks {
			landmarks = append(landmarks, entity.NearbyLandmarkItem{Name: lm, DistanceKm: 0.5, CategoryValue: "general"})
		}
		detail.NearbyLandmarks = landmarks
	}

	stall := &entity.Stall{
		StallOwnerID:         ownerID,
		Title:                req.Title,
		ThumbnailURL:         thumbPtr,
		PropertyType:         req.PropertyType,
		PermanenceType:       entity.StallPermanenceType(req.PermanenceType),
		Placement:            entity.StallPlacementType(req.Placement),
		SizeSqm:              req.SizeSqm,
		FloorLevel:           req.FloorLevel,
		City:                 req.City,
		Province:             req.Province,
		CountryCode:          countryCode,
		Latitude:             req.Latitude,
		Longitude:            req.Longitude,
		AllowedPaymentCycles: req.AllowedPaymentCycles,
		EventRate:            req.EventRate,
		MonthlyRate:          req.MonthlyRate,
		QuarterlyRate:        req.QuarterlyRate,
		SemesterlyRate:       req.SemesterlyRate,
		YearlyRate:           req.YearlyRate,
		SecurityDeposit:      req.SecurityDeposit,
		IsPublished:          req.IsPublished,
		Detail:               detail,
	}

	if err := u.StallRepository.Create(ctx, stall); err != nil {
		return dto.StallDetailResponse{}, err
	}
	return u.GetByID(ctx, stall.ID)
}
