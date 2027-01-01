package usecase

import (
	"context"
	"fmt"
	authRepo "lapakita-backend/internal/feature/auth/repository"
	"strings"
	"time"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/stall/dto"
	"lapakita-backend/internal/feature/stall/repository"
	"lapakita-backend/pkg/api"
	"lapakita-backend/pkg/storage"
	"lapakita-backend/pkg/utils"

	"github.com/google/uuid"
)

type StallUsecase struct {
	StallRepository *repository.StallRepository
	AuthRepository  *authRepo.AuthRepository
	SeaweedFS       *storage.SeaweedFSService
}

func NewStallUsecase(repo *repository.StallRepository, userRepo *authRepo.AuthRepository, seaweed *storage.SeaweedFSService) *StallUsecase {
	return &StallUsecase{
		StallRepository: repo,
		AuthRepository:  userRepo,
		SeaweedFS:       seaweed,
	}
}

func UploadMediaToSeaweedFS(ctx context.Context, seaweed *storage.SeaweedFSService, source string, folder string) (string, error) {
	cleanSource := strings.TrimSpace(source)
	if cleanSource == "" {
		return "", nil
	}
	if seaweed.IsStoredURL(cleanSource) {
		return cleanSource, nil
	}

	fileName := fmt.Sprintf("stall_%s.jpg", uuid.New().String())
	seaweedURL, err := seaweed.UploadFromURL(ctx, cleanSource, fileName, folder)
	if err != nil {
		return "", err
	}
	return seaweedURL, nil
}

func ProcessDisplayMedia(ctx context.Context, seaweed *storage.SeaweedFSService, media dto.DisplayMediaDTO) (entity.DisplayMedia, error) {
	mainImg, err := UploadMediaToSeaweedFS(ctx, seaweed, media.MainImage, "/stalls/main")
	if err != nil {
		return entity.DisplayMedia{}, err
	}

	facilityImgs := make([]entity.FacilityImage, 0, len(media.FacilityImages))
	for _, img := range media.FacilityImages {
		uploaded, err := UploadMediaToSeaweedFS(ctx, seaweed, img, "/stalls/facilities")
		if err != nil {
			return entity.DisplayMedia{}, err
		}
		if uploaded != "" {
			facilityImgs = append(facilityImgs, entity.FacilityImage{URL: uploaded})
		}
	}

	return entity.DisplayMedia{
		MainImage:      mainImg,
		FacilityImages: facilityImgs,
	}, nil
}

func ProcessLegalDocs(ctx context.Context, seaweed *storage.SeaweedFSService, docs []string) ([]string, error) {
	uploadedDocs := make([]string, 0, len(docs))
	for _, doc := range docs {
		uploaded, err := UploadMediaToSeaweedFS(ctx, seaweed, doc, "/stalls/documents")
		if err != nil {
			return nil, err
		}
		if uploaded != "" {
			uploadedDocs = append(uploadedDocs, uploaded)
		}
	}
	return uploadedDocs, nil
}

func DaysUntilDate(dateValue string) int {
	deadline, err := time.ParseInLocation("2006-01-02", dateValue, time.Local)
	if err != nil {
		return 0
	}
	now := time.Now()
	today := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, time.Local)
	return int(deadline.Sub(today).Hours() / 24)
}

func calculateEventDurationDays(schedule *entity.EventSchedule) int {
	if schedule == nil || schedule.StartDate == "" || schedule.EndDate == "" {
		return 1
	}
	t1, err1 := time.Parse("2006-01-02", schedule.StartDate)
	t2, err2 := time.Parse("2006-01-02", schedule.EndDate)
	if err1 != nil || err2 != nil {
		return 1
	}
	return int(t2.Sub(t1).Hours()/24) + 1
}

func normalizeTemporaryOperatingHours(permanence entity.StallPermanenceType, operatingHours *entity.OperatingHours) {
	if permanence == entity.StallPermanenceTemporary && operatingHours != nil {
		operatingHours.Is24Hours = false
	}
}

func MapToCompactResponse(s *entity.Stall) dto.CompactStallResponse {
	d := s.Detail
	if d == nil {
		d = &entity.StallDetail{}
	}

	areaStr := s.City
	if d.District != nil && *d.District != "" {
		areaStr = *d.District
	} else if d.Suburb != nil && *d.Suburb != "" {
		areaStr = *d.Suburb
	} else if d.StreetAddress != "" {
		areaStr = d.StreetAddress
	}

	imgURL := d.DisplayMedia.MainImage
	if s.ThumbnailURL != nil && *s.ThumbnailURL != "" {
		imgURL = *s.ThumbnailURL
	}

	locationSummary := dto.StallLocationSummary{
		Area:        areaStr,
		City:        s.City,
		CountryCode: s.CountryCode,
	}

	cheapestVal, periodKey := CalculateCheapestPrice(s)
	priceFormatted := fmt.Sprintf("Rp %s", utils.FormatRupiah(cheapestVal))

	base := dto.BaseStallResponse{
		ID:                     api.EncodeResponse(s.ID),
		Title:                  s.Title,
		ImageURL:               imgURL,
		Location:               locationSummary,
		PropertyType:           s.PropertyType,
		Placement:              string(s.Placement),
		CheapestPriceFormatted: priceFormatted,
		CheapestPricePeriod:    periodKey,
		SecurityDeposit:        s.SecurityDeposit,
		AllowedPaymentCycles:   s.AllowedPaymentCycles,
		Rating:                 s.RatingAvg,
		ReviewCount:            s.ReviewCount,
	}

	buildOperatingHours := func() dto.StallOperatingHours {
		oh := dto.StallOperatingHours{
			Open:               "10:00",
			Close:              "22:00",
			Is24Hours:          false,
			OperatingDays:      d.EventOperatingDays,
			OperatingDaysCount: len(d.EventOperatingDays),
		}
		if d.OperatingHours != nil {
			oh.Open = d.OperatingHours.OpeningTime
			oh.Close = d.OperatingHours.ClosingTime
			if s.PermanenceType != entity.StallPermanenceTemporary {
				oh.Is24Hours = d.OperatingHours.Is24Hours
			}
		}
		return oh
	}

	buildLeaseSummary := func() dto.StallLeaseSummary {
		minMonths := 1
		if d.MinimumLeaseMonths != nil {
			minMonths = *d.MinimumLeaseMonths
		}
		return dto.StallLeaseSummary{
			MinimumLeaseMonths: minMonths,
			StartDateOptions:   d.StartDateOptions,
		}
	}

	switch s.PermanenceType {
	case entity.StallPermanenceSemi:
		res := dto.SemiPermanentStallResponse{
			BaseStallResponse: base,
			PermanenceType:    "semi-permanent",
			SizeSqm:           utils.GetFloatVal(s.SizeSqm),
			Lease:             buildLeaseSummary(),
			OperatingHours:    buildOperatingHours(),
		}
		return dto.CompactStallResponse{SemiPermanentStallResponse: &res}

	case entity.StallPermanenceTemporary:
		event := dto.StallEventSummary{
			DurationDays: calculateEventDurationDays(d.EventSchedule),
		}
		if d.EventSchedule != nil {
			event.StartDate = d.EventSchedule.StartDate
			event.EndDate = d.EventSchedule.EndDate
			event.DaysUntilEventStart = DaysUntilDate(d.EventSchedule.StartDate)
			event.RegistrationDeadline = d.EventSchedule.RegistrationDeadline
			event.RegistrationDeadlineDays = DaysUntilDate(d.EventSchedule.RegistrationDeadline)
		}
		if d.SlotInfo != nil {
			event.TotalSlots = d.SlotInfo.TotalSlots
			event.AvailableSlots = d.SlotInfo.AvailableSlots
		}

		res := dto.TemporaryStallResponse{
			BaseStallResponse: base,
			PermanenceType:    "temporary",
			OperatingHours:    buildOperatingHours(),
			Event:             event,
		}
		return dto.CompactStallResponse{TemporaryStallResponse: &res}

	default:
		floors := 1
		if s.FloorLevel != nil {
			floors = *s.FloorLevel
		}

		res := dto.PermanentStallResponse{
			BaseStallResponse: base,
			PermanenceType:    "permanent",
			Space: dto.StallSpace{
				SizeSqm:    utils.GetFloatVal(s.SizeSqm),
				FloorCount: floors,
			},
			Lease: buildLeaseSummary(),
		}
		return dto.CompactStallResponse{PermanentStallResponse: &res}
	}
}

func CalculateCheapestPrice(s *entity.Stall) (float64, string) {
	minPrice := 0.0
	period := "month"

	if s.EventRate != nil && *s.EventRate > 0 {
		minPrice = *s.EventRate
		period = "event"
	}
	if s.MonthlyRate != nil && *s.MonthlyRate > 0 && (minPrice == 0 || *s.MonthlyRate < minPrice) {
		minPrice = *s.MonthlyRate
		period = "month"
	}
	if s.QuarterlyRate != nil && *s.QuarterlyRate > 0 && (minPrice == 0 || *s.QuarterlyRate < minPrice) {
		minPrice = *s.QuarterlyRate
		period = "quarter"
	}
	if s.SemesterlyRate != nil && *s.SemesterlyRate > 0 && (minPrice == 0 || *s.SemesterlyRate < minPrice) {
		minPrice = *s.SemesterlyRate
		period = "semester"
	}
	if s.YearlyRate != nil && *s.YearlyRate > 0 && (minPrice == 0 || *s.YearlyRate < minPrice) {
		minPrice = *s.YearlyRate
		period = "year"
	}

	return minPrice, period
}

func MapToDetailResponse(s *entity.Stall, owner *entity.User) dto.StallDetailResponse {
	d := s.Detail
	if d == nil {
		d = &entity.StallDetail{}
	}

	if owner == nil {
		owner = s.Owner
	}

	ownerSummary := dto.OwnerProfileSummary{
		ID:          api.EncodeResponse(s.StallOwnerID),
		Name:        "Unknown Owner",
		Contact:     "",
		AvatarURL:   "",
		Rating:      5.0,
		ReviewCount: 0,
		JoinedYear:  fmt.Sprintf("%d", time.Now().Year()),
	}

	if owner != nil {
		ownerSummary.Name = owner.Name
		ownerSummary.ContactDialCode = owner.PhoneNumbers.GetDialCodeForRole("owner")
		ownerSummary.Contact = owner.PhoneNumbers.GetNumberForRole("owner")

		avatarURL := ""
		if profile, exists := owner.RoleProfiles["owner"]; exists && profile.AvatarURL != "" {
			avatarURL = profile.AvatarURL
		} else if owner.DefaultAvatarURL != nil {
			avatarURL = *owner.DefaultAvatarURL
		}
		ownerSummary.AvatarURL = avatarURL
		ownerSummary.JoinedYear = fmt.Sprintf("%d", owner.CreatedAt.Year())
	}

	facilityImgs := make([]dto.FacilityImageDTO, 0, len(d.DisplayMedia.FacilityImages))
	for idx, imgVal := range d.DisplayMedia.FacilityImages {
		facilityImgs = append(facilityImgs, dto.FacilityImageDTO{
			ID:      fmt.Sprintf("img-%d", idx+1),
			URL:     imgVal.URL,
			Caption: fmt.Sprintf("Facility Image %d", idx+1),
		})
	}

	virtualTour := ""
	if d.DisplayMedia.VirtualTour360URL != nil {
		virtualTour = *d.DisplayMedia.VirtualTour360URL
	}

	mediaDTO := dto.StallMediaDTO{
		MainImage:         d.DisplayMedia.MainImage,
		FacilityImages:    facilityImgs,
		VirtualTour360URL: &virtualTour,
	}

	suburb := ""
	if d.Suburb != nil {
		suburb = *d.Suburb
	}
	district := ""
	if d.District != nil {
		district = *d.District
	}
	postalCode := ""
	if d.PostalCode != nil {
		postalCode = *d.PostalCode
	}
	mapURL := ""
	if d.MapURL != nil {
		mapURL = *d.MapURL
	}
	embeddedMapURL := ""
	if d.EmbeddedMapURL != nil {
		embeddedMapURL = *d.EmbeddedMapURL
	}

	addressDTO := dto.StallAddressDTO{
		Street:         d.StreetAddress,
		Suburb:         suburb,
		District:       district,
		City:           s.City,
		Country:        d.Country,
		CountryCode:    s.CountryCode,
		Province:       s.Province,
		PostalCode:     postalCode,
		MapURL:         mapURL,
		EmbeddedMapURL: embeddedMapURL,
	}

	nearbyLandmarks := make([]dto.NearbyLandmarkDTO, 0, len(d.NearbyLandmarks))
	for _, l := range d.NearbyLandmarks {
		nearbyLandmarks = append(nearbyLandmarks, dto.NearbyLandmarkDTO{
			CategoryValue: l.CategoryValue,
			Name:          l.Name,
			DistanceKm:    l.DistanceKm,
		})
	}

	pricingDTO := dto.MultiPeriodPricing{
		EventRate:            s.EventRate,
		MonthlyRate:          s.MonthlyRate,
		QuarterlyRate:        s.QuarterlyRate,
		SemesterlyRate:       s.SemesterlyRate,
		YearlyRate:           s.YearlyRate,
		SecurityDeposit:      s.SecurityDeposit,
		AllowedPaymentCycles: s.AllowedPaymentCycles,
	}

	desc := ""
	if d.Description != nil {
		desc = *d.Description
	}
	utilityTerms := ""
	if d.UtilityTerms != nil {
		utilityTerms = *d.UtilityTerms
	}

	buildOperatingHoursDetail := func() dto.StallOperatingHoursDetail {
		opHours := dto.StallOperatingHoursDetail{
			OperatingDays:      d.EventOperatingDays,
			OperatingDaysCount: len(d.EventOperatingDays),
		}
		if d.OperatingHours != nil {
			opHours.OpeningTime = d.OperatingHours.OpeningTime
			opHours.ClosingTime = d.OperatingHours.ClosingTime
			if s.PermanenceType != entity.StallPermanenceTemporary {
				opHours.Is24Hours = d.OperatingHours.Is24Hours
			}
		}
		return opHours
	}

	switch s.PermanenceType {
	case entity.StallPermanenceSemi:
		parentComplex := ""
		if d.ParentComplexName != nil {
			parentComplex = *d.ParentComplexName
		}
		minMonths := 1
		if d.MinimumLeaseMonths != nil {
			minMonths = *d.MinimumLeaseMonths
		}

		res := dto.SemiPermanentStallDetail{
			ID:                    api.EncodeResponse(s.ID),
			Title:                 s.Title,
			Description:           desc,
			Media:                 mediaDTO,
			PropertyType:          s.PropertyType,
			PropertyTypeValue:     s.PropertyType,
			Placement:             string(s.Placement),
			ElectricityCapacityVA: utils.GetIntVal(d.ElectricityCapacityVA),
			Address:               addressDTO,
			NearbyLandmarks:       nearbyLandmarks,
			Pricing:               pricingDTO,
			FacilityValues:        d.FacilityValues,
			HouseRules:            d.HouseRules,
			Rating:                s.RatingAvg,
			ReviewCount:           s.ReviewCount,
			Owner:                 ownerSummary,
			PermanenceType:        "semi-permanent",
			ParentComplexName:     parentComplex,
			OperatingHours:        buildOperatingHoursDetail(),
			LeaseRules: dto.PermanentLeaseRules{
				MinimumLeaseMonths: minMonths,
				StartDateOptions:   d.StartDateOptions,
				UtilityTerms:       utilityTerms,
			},
		}
		return dto.StallDetailResponse{SemiPermanentStallDetail: &res}

	case entity.StallPermanenceTemporary:
		eventMeta := dto.StallEventMeta{
			DurationDays: calculateEventDurationDays(d.EventSchedule),
		}
		if d.EventSchedule != nil {
			eventMeta.EventName = d.EventSchedule.EventName
			eventMeta.EventStartDate = d.EventSchedule.StartDate
			eventMeta.EventEndDate = d.EventSchedule.EndDate
			eventMeta.DaysUntilEventStart = DaysUntilDate(d.EventSchedule.StartDate)
			eventMeta.RegistrationDeadline = d.EventSchedule.RegistrationDeadline
			eventMeta.RegistrationDeadlineDaysBefore = DaysUntilDate(d.EventSchedule.RegistrationDeadline)
		}
		if d.SlotInfo != nil {
			eventMeta.TotalSlots = d.SlotInfo.TotalSlots
			eventMeta.AvailableSlots = d.SlotInfo.AvailableSlots
		}

		res := dto.TemporaryStallDetail{
			ID:                    api.EncodeResponse(s.ID),
			Title:                 s.Title,
			Description:           desc,
			Media:                 mediaDTO,
			PropertyType:          s.PropertyType,
			PropertyTypeValue:     s.PropertyType,
			Placement:             string(s.Placement),
			ElectricityCapacityVA: utils.GetIntVal(d.ElectricityCapacityVA),
			Address:               addressDTO,
			NearbyLandmarks:       nearbyLandmarks,
			Pricing:               pricingDTO,
			FacilityValues:        d.FacilityValues,
			HouseRules:            d.HouseRules,
			Rating:                s.RatingAvg,
			ReviewCount:           s.ReviewCount,
			Owner:                 ownerSummary,
			PermanenceType:        "temporary",
			OperatingHours:        buildOperatingHoursDetail(),
			EventMeta:             eventMeta,
			LeaseRules: dto.TemporaryLeaseRules{
				StartDateOptions: d.StartDateOptions,
				UtilityTerms:     utilityTerms,
			},
		}
		return dto.StallDetailResponse{TemporaryStallDetail: &res}

	default:
		minMonths := 1
		if d.MinimumLeaseMonths != nil {
			minMonths = *d.MinimumLeaseMonths
		}

		res := dto.PermanentStallDetail{
			ID:                    api.EncodeResponse(s.ID),
			Title:                 s.Title,
			Description:           desc,
			Media:                 mediaDTO,
			PropertyType:          s.PropertyType,
			PropertyTypeValue:     s.PropertyType,
			Placement:             string(s.Placement),
			ElectricityCapacityVA: utils.GetIntVal(d.ElectricityCapacityVA),
			Address:               addressDTO,
			NearbyLandmarks:       nearbyLandmarks,
			Pricing:               pricingDTO,
			FacilityValues:        d.FacilityValues,
			HouseRules:            d.HouseRules,
			Rating:                s.RatingAvg,
			ReviewCount:           s.ReviewCount,
			Owner:                 ownerSummary,
			PermanenceType:        "permanent",
			SizeSqm:               utils.GetFloatVal(s.SizeSqm),
			Dimensions: dto.StallDimensions{
				LengthMeters: utils.GetFloatVal(d.LengthMeters),
				WidthMeters:  utils.GetFloatVal(d.WidthMeters),
			},
			FloorLevel: utils.GetIntVal(s.FloorLevel),
			LeaseRules: dto.PermanentLeaseRules{
				MinimumLeaseMonths: minMonths,
				StartDateOptions:   d.StartDateOptions,
				UtilityTerms:       utilityTerms,
			},
		}
		return dto.StallDetailResponse{PermanentStallDetail: &res}
	}
}
