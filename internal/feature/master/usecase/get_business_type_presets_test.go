package usecase

import (
	"testing"

	"lapakita-backend/internal/entity"
)

func TestExtractOperatingHourRangeExcludes24HoursForTemporary(t *testing.T) {
	minHour, maxHour := 10.0, 14.0
	day := 24.0
	children := []entity.StallValuationPreset{
		{MinRange: &minHour, MaxRange: &maxHour, ApplicableBusinessTypeIDs: entity.StringArray{"business-type"}},
		{MinRange: &day, MaxRange: &day, ApplicableBusinessTypeIDs: entity.StringArray{"business-type"}},
	}

	min, max, ok := extractOperatingHourRange(children, "business-type", "temporary")
	if !ok {
		t.Fatal("expected the non-24-hour preset range")
	}
	if min != minHour || max != maxHour {
		t.Fatalf("got range %v-%v, want %v-%v", min, max, minHour, maxHour)
	}
}

func TestExtractOperatingHourRangeKeeps24HoursForSemiPermanent(t *testing.T) {
	day := 24.0
	children := []entity.StallValuationPreset{
		{MinRange: &day, MaxRange: &day, ApplicableBusinessTypeIDs: entity.StringArray{"business-type"}},
	}

	min, max, ok := extractOperatingHourRange(children, "business-type", "semi-permanent")
	if !ok || min != day || max != day {
		t.Fatalf("got range %v-%v, ok=%t; want 24-24, ok=true", min, max, ok)
	}
}
