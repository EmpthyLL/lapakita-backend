package repository

import (
	"context"
	"errors"
	"fmt"
	"strconv"
	"strings"

	"lapakita-backend/internal/entity"
	"lapakita-backend/internal/feature/stall/dto"
	"lapakita-backend/pkg/api"
	"lapakita-backend/pkg/database"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

type StallRepository struct {
	db *gorm.DB
}

func NewStallRepository(db *gorm.DB) *StallRepository {
	return &StallRepository{db: db}
}

func (r *StallRepository) Create(ctx context.Context, stall *entity.Stall) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		detail := stall.Detail
		stall.Detail = nil

		if err := tx.Create(stall).Error; err != nil {
			return err
		}
		if detail != nil {
			detail.StallID = stall.ID
			if err := tx.Create(detail).Error; err != nil {
				return err
			}
			stall.Detail = detail
		}
		return nil
	})
}

func (r *StallRepository) FindByID(ctx context.Context, id uuid.UUID) (*entity.Stall, error) {
	var stall entity.Stall
	err := r.db.WithContext(ctx).
		Preload("Detail").
		Where("stalls.deleted_at IS NULL").
		First(&stall, "stalls.id = ?", id).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	return &stall, err
}

func (r *StallRepository) Update(ctx context.Context, stall *entity.Stall) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		detail := stall.Detail
		stall.Detail = nil

		if err := tx.Save(stall).Error; err != nil {
			return err
		}
		if detail != nil {
			detail.StallID = stall.ID
			if err := tx.Save(detail).Error; err != nil {
				return err
			}
			stall.Detail = detail
		}
		return nil
	})
}

func (r *StallRepository) Delete(ctx context.Context, id uuid.UUID) error {
	return database.RunInTransaction(ctx, r.db, func(tx *gorm.DB) error {
		return tx.Model(&entity.Stall{}).Where("id = ?", id).Update("deleted_at", gorm.Expr("NOW()")).Error
	})
}

func cleanLocationComponent(val string) string {
	cleaned := strings.TrimSpace(val)

	cleaned = strings.TrimPrefix(cleaned, "City of ")
	cleaned = strings.TrimPrefix(cleaned, "Regency of ")
	cleaned = strings.TrimPrefix(cleaned, "Province of ")
	cleaned = strings.TrimPrefix(cleaned, "Special Region of ")
	cleaned = strings.TrimPrefix(cleaned, "Special Capital Region of ")

	cleaned = strings.TrimPrefix(cleaned, "Kota ")
	cleaned = strings.TrimPrefix(cleaned, "Kabupaten ")
	cleaned = strings.TrimPrefix(cleaned, "Provinsi ")
	cleaned = strings.TrimPrefix(cleaned, "Propinsi ")
	cleaned = strings.TrimPrefix(cleaned, "Daerah Khusus Ibukota ")
	cleaned = strings.TrimPrefix(cleaned, "Daerah Istimewa ")

	cleaned = strings.TrimSuffix(cleaned, " City")
	cleaned = strings.TrimSuffix(cleaned, " Regency")

	return strings.TrimSpace(cleaned)
}

func translateDirection(val string) string {
	if val == "" {
		return val
	}

	directions := map[string]string{
		"North ":     " Utara",
		"South ":     " Selatan",
		"West ":      " Barat",
		"East ":      " Timur",
		"Central ":   " Tengah",
		"Southeast ": " Tenggara",
		"Southwest ": " Barat Daya",
		"Northeast ": " Timur Laut",
		"Northwest ": " Barat Laut",
	}

	for engPrefix, idSuffix := range directions {
		if strings.HasPrefix(val, engPrefix) {
			baseName := strings.TrimPrefix(val, engPrefix)
			return baseName + idSuffix
		}
	}

	return val
}

func normalizeLocationPart(value string) string {
	cleaned := cleanLocationComponent(value)
	translated := translateDirection(cleaned)
	return strings.ToLower(strings.TrimSpace(translated))
}

func applyLocationFilter(query *gorm.DB, location string) *gorm.DB {
	parts := strings.Split(location, ",")
	for _, rawPart := range parts {
		part := normalizeLocationPart(rawPart)
		if part == "" || part == "indonesia" {
			continue
		}

		likePart := "%" + part + "%"
		query = query.Where(
			"(LOWER(stall_details.street_address) LIKE ? OR LOWER(stall_details.suburb) LIKE ? OR LOWER(stall_details.district) LIKE ? OR LOWER(stalls.city) LIKE ? OR LOWER(stalls.province) LIKE ? OR LOWER(stall_details.country) LIKE ? OR LOWER(stalls.country_code) LIKE ?)",
			likePart, likePart, likePart, likePart, likePart, likePart, likePart,
		)
	}
	return query
}

func (r *StallRepository) Search(ctx context.Context, req dto.SearchStallRequest) ([]entity.Stall, api.PaginationMeta, error) {
	var stalls []entity.Stall
	var meta api.PaginationMeta

	query := r.db.WithContext(ctx).
		Model(&entity.Stall{}).
		Joins("LEFT JOIN stall_details ON stall_details.stall_id = stalls.id").
		Preload("Detail").
		Where("stalls.deleted_at IS NULL AND stalls.is_published = ?", true)

	// Filter stall temporary yang masih aktif
	query = query.Where(
		"stalls.permanence_type != ? OR ("+
			"(stall_details.event_schedule->>'end_date')::date >= CURRENT_DATE AND "+
			"(stall_details.event_schedule->>'registration_deadline' IS NULL OR (stall_details.event_schedule->>'registration_deadline')::date >= CURRENT_DATE)"+
			")",
		entity.StallPermanenceTemporary,
	)

	if req.Location != "" {
		query = applyLocationFilter(query, req.Location)
	}
	if req.PermanenceType != "" {
		query = query.Where("stalls.permanence_type = ?", req.PermanenceType)
	}
	if req.Placement != "" {
		query = query.Where("stalls.placement = ?", req.Placement)
	}
	if len(req.PropertyType) > 0 {
		query = query.Where("stalls.property_type IN ?", req.PropertyType)
	}
	if req.BusinessType != "" {
		query = query.Where(
			"(stalls.permanence_type != 'temporary' OR (stall_details.allowed_business_type_ids::jsonb @> ? OR jsonb_array_length(stall_details.allowed_business_type_ids) = 0))",
			fmt.Sprintf(`["%s"]`, req.BusinessType),
		)
	}
	if req.PaymentCycle != "" {
		query = query.Where("stalls.allowed_payment_cycles::jsonb @> ?", fmt.Sprintf(`["%s"]`, req.PaymentCycle))
	}

	for _, lm := range req.LandmarkEntries {
		if lm.Landmark != "" {
			lmSearch := "%" + strings.ToLower(lm.Landmark) + "%"
			query = query.Where("EXISTS (SELECT 1 FROM jsonb_array_elements(stall_details.nearby_landmarks) elem WHERE LOWER(elem->>'name') LIKE ?)", lmSearch)
		}
		if lm.Radius != "" {
			if radiusFloat, err := strconv.ParseFloat(lm.Radius, 64); err == nil && radiusFloat > 0 {
				query = query.Where("EXISTS (SELECT 1 FROM jsonb_array_elements(stall_details.nearby_landmarks) elem WHERE (elem->>'distanceKm')::numeric <= ?)", radiusFloat)
			}
		}
	}

	// Tentukan kolom harga dinamis berdasarkan paymentCycle & permanenceType
	var priceExpr string
	switch strings.ToLower(strings.TrimSpace(req.PaymentCycle)) {
	case "event":
		priceExpr = "stalls.event_rate"
	case "month":
		priceExpr = "stalls.monthly_rate"
	case "quarter":
		priceExpr = "stalls.quarterly_rate"
	case "semester":
		priceExpr = "stalls.semesterly_rate"
	case "year":
		priceExpr = "stalls.yearly_rate"
	default:
		if req.PermanenceType == string(entity.StallPermanenceTemporary) {
			priceExpr = "stalls.event_rate"
		} else {
			priceExpr = "COALESCE(stalls.monthly_rate, stalls.quarterly_rate, stalls.semesterly_rate, stalls.yearly_rate, stalls.event_rate)"
		}
	}

	// Harga & Deposit
	if req.RentRange[1] > 0 {
		query = query.Where(fmt.Sprintf("%s BETWEEN ? AND ?", priceExpr), req.RentRange[0], req.RentRange[1])
	}
	if req.DepositRange[1] > 0 {
		query = query.Where("stalls.security_deposit BETWEEN ? AND ?", req.DepositRange[0], req.DepositRange[1])
	}

	// Ruang (Permanent & Semi-Permanent)
	if req.SizeRange[1] > 0 {
		query = query.Where("stalls.size_sqm BETWEEN ? AND ?", req.SizeRange[0], req.SizeRange[1])
	}
	if req.FloorCountRange[1] > 0 {
		query = query.Where("stalls.floor_level BETWEEN ? AND ?", req.FloorCountRange[0], req.FloorCountRange[1])
	}

	// Min Lease (Permanent & Semi-Permanent)
	if req.MinLeasePeriod != "" {
		if months, err := strconv.Atoi(req.MinLeasePeriod); err == nil && months > 0 {
			query = query.Where("stall_details.minimum_lease_months <= ?", months)
		}
	}

	// Start Date (Permanent & Semi-Permanent)
	if req.StartDate != "" {
		query = query.Where("stall_details.start_date_options::jsonb @> ?", fmt.Sprintf(`["%s"]`, req.StartDate))
	}

	// 24 Jam (Semi-Permanent & Temporary)
	if req.Is24Hours != nil {
		query = query.Where(
			"COALESCE((stall_details.operating_hours->>'is_24_hours')::boolean, false) = ?",
			*req.Is24Hours,
		)
	}

	// Jam Buka & Tutup Spesifik (Semi-Permanent & Temporary)
	if req.OpeningTime != "" {
		query = query.Where(
			"(COALESCE((stall_details.operating_hours->>'is_24_hours')::boolean, false) = true OR "+
				"(stall_details.operating_hours->>'opening_time')::time <= ?::time)",
			req.OpeningTime,
		)
	}
	if req.ClosingTime != "" {
		query = query.Where(
			"(COALESCE((stall_details.operating_hours->>'is_24_hours')::boolean, false) = true OR "+
				"CASE WHEN (stall_details.operating_hours->>'closing_time')::time <= (stall_details.operating_hours->>'opening_time')::time "+
				"THEN true ELSE (stall_details.operating_hours->>'closing_time')::time >= ?::time END)",
			req.ClosingTime,
		)
	}

	// Jumlah Jam Operasi per Hari - MINIMAL (Semi-Permanent & Temporary)
	if req.OperatingHoursCount != nil && *req.OperatingHoursCount > 0 {
		query = query.Where(
			"(COALESCE((stall_details.operating_hours->>'is_24_hours')::boolean, false) = true OR "+
				"((EXTRACT(EPOCH FROM ((stall_details.operating_hours->>'closing_time')::time - (stall_details.operating_hours->>'opening_time')::time)) / 3600) + "+
				"CASE WHEN (stall_details.operating_hours->>'closing_time')::time <= (stall_details.operating_hours->>'opening_time')::time THEN 24 ELSE 0 END) >= ?)",
			*req.OperatingHoursCount,
		)
	}

	// Jumlah Hari Operasi - MINIMAL (Semi-Permanent & Temporary)
	if req.OperatingDaysCount != nil && *req.OperatingDaysCount > 0 {
		query = query.Where(
			"jsonb_array_length(COALESCE(stall_details.event_operating_days, '[]'::jsonb)) >= ?",
			*req.OperatingDaysCount,
		)
	}

	// Hari Operasi Spesifik - SEMUA yang dipilih harus tersedia (Semi-Permanent & Temporary)
	for _, day := range req.OperatingDays {
		if d := strings.TrimSpace(strings.ToLower(day)); d != "" {
			query = query.Where(
				"COALESCE(stall_details.event_operating_days, '[]'::jsonb) @> ?",
				fmt.Sprintf(`["%s"]`, d),
			)
		}
	}

	// Event Meta (Temporary)
	if req.EventDurationDays != nil && *req.EventDurationDays > 0 {
		query = query.Where(
			"((stall_details.event_schedule->>'end_date')::date - (stall_details.event_schedule->>'start_date')::date + 1) >= ?",
			*req.EventDurationDays,
		)
	}
	if req.MinDaysBeforeEvent != nil && *req.MinDaysBeforeEvent > 0 {
		query = query.Where(
			"((stall_details.event_schedule->>'start_date')::date - CURRENT_DATE) >= ?",
			*req.MinDaysBeforeEvent,
		)
	}
	if req.RegistrationDeadline != "" {
		query = query.Where("(stall_details.event_schedule->>'registration_deadline')::date <= ?::date", req.RegistrationDeadline)
	}

	for _, facility := range req.Facilities {
		query = query.Where("stall_details.facility_values::jsonb @> ?", fmt.Sprintf(`["%s"]`, facility))
	}

	var orderClause string
	switch req.SortBy {
	case "price-asc":
		orderClause = fmt.Sprintf("%s ASC", priceExpr)
	case "price-desc":
		orderClause = fmt.Sprintf("%s DESC", priceExpr)
	case "rating":
		query = query.Where("stalls.rating_avg >= 4.8")
		orderClause = "stalls.rating_avg DESC"
	case "reviews":
		orderClause = "stalls.review_count DESC"
	case "size-desc":
		orderClause = "stalls.size_sqm DESC"
	case "recommended":
		orderClause = "stalls.rating_avg DESC, stalls.review_count DESC"
	default:
		orderClause = "stalls.created_at DESC"
	}

	err := database.AutoPaginate(
		query,
		req.BasePaginationRequest,
		"stalls",
		&stalls,
		&meta,
		orderClause,
	)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	return stalls, meta, nil
}

func (r *StallRepository) FindByOwnerID(ctx context.Context, req dto.GetOwnerStallsRequest) ([]entity.Stall, api.PaginationMeta, error) {
	var stalls []entity.Stall
	var meta api.PaginationMeta

	ownerUUID, err := api.DecodeRequest(req.OwnerID)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	query := r.db.WithContext(ctx).
		Model(&entity.Stall{}).
		Joins("LEFT JOIN stall_details ON stall_details.stall_id = stalls.id").
		Preload("Detail").
		Where("stalls.deleted_at IS NULL AND stalls.stall_owner_id = ?", ownerUUID)

	if req.Title != "" {
		query = query.Where("LOWER(stalls.title) LIKE ?", "%"+strings.ToLower(req.Title)+"%")
	}
	if req.PropertyType != "" {
		query = query.Where("stalls.property_type = ?", req.PropertyType)
	}
	if req.PermanenceType != "" {
		query = query.Where("stalls.permanence_type = ?", req.PermanenceType)
	}
	if req.Placement != "" {
		query = query.Where("stalls.placement = ?", req.Placement)
	}
	if req.Location != "" {
		query = applyLocationFilter(query, req.Location)
	}
	if req.IsPublished != nil {
		query = query.Where("stalls.is_published = ?", *req.IsPublished)
	}

	err = database.AutoPaginate(
		query,
		req.BasePaginationRequest,
		"stalls",
		&stalls,
		&meta,
		"stalls.created_at DESC",
	)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	return stalls, meta, nil
}

func (r *StallRepository) FindSimilar(ctx context.Context, currentStall *entity.Stall, req dto.GetSimilarStallsRequest) ([]entity.Stall, api.PaginationMeta, error) {
	var stalls []entity.Stall
	var meta api.PaginationMeta

	query := r.db.WithContext(ctx).
		Model(&entity.Stall{}).
		Preload("Detail").
		Where("stalls.deleted_at IS NULL AND stalls.is_published = ?", true).
		Where("stalls.id != ?", currentStall.ID)

	query = query.Where(
		"LOWER(stalls.city) = LOWER(?) OR stalls.property_type = ? OR stalls.permanence_type = ?",
		currentStall.City, currentStall.PropertyType, currentStall.PermanenceType,
	)

	orderByQuery := fmt.Sprintf(
		"CASE WHEN LOWER(stalls.city) = LOWER('%s') THEN 1 ELSE 2 END ASC, "+
			"CASE WHEN stalls.property_type = '%s' THEN 1 ELSE 2 END ASC, "+
			"stalls.rating_avg DESC, stalls.created_at DESC",
		strings.ReplaceAll(currentStall.City, "'", "''"),
		strings.ReplaceAll(currentStall.PropertyType, "'", "''"),
	)

	err := database.AutoPaginate(
		query,
		req.BasePaginationRequest,
		"stalls",
		&stalls,
		&meta,
		orderByQuery,
	)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	return stalls, meta, nil
}
