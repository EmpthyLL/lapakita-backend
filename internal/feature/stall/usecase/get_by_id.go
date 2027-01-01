package usecase

import (
	"context"
	"errors"

	"lapakita-backend/internal/feature/stall/dto"

	"github.com/google/uuid"
)

func (u *StallUsecase) GetByID(ctx context.Context, id uuid.UUID) (dto.StallDetailResponse, error) {
	stall, err := u.StallRepository.FindByID(ctx, id)
	if err != nil || stall == nil {
		return dto.StallDetailResponse{}, errors.New("stall not found")
	}

	ownerUser := stall.Owner
	if ownerUser == nil {
		ownerUser, err = u.AuthRepository.FindUserByID(ctx, stall.StallOwnerID)
		if err != nil {
			return dto.StallDetailResponse{}, err
		}
	}

	return MapToDetailResponse(stall, ownerUser), nil
}
