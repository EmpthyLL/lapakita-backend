package usecase

import (
	"context"

	"lapakita-backend/internal/feature/master/dto"
	"lapakita-backend/pkg/api"
)

func (u *MasterUsecase) GetBusinessTypes(ctx context.Context, lang string, req *dto.GetBusinessTypesRequest) ([]dto.BusinessTypeResponse, api.PaginationMeta, error) {
	activeLang := req.Lang
	if activeLang == "" {
		activeLang = lang
	}
	if activeLang != "id" && activeLang != "en" {
		activeLang = "en"
	}

	items, meta, err := u.Repo.GetBusinessTypes(ctx, activeLang, req)
	if err != nil {
		return nil, api.PaginationMeta{}, err
	}

	responses := make([]dto.BusinessTypeResponse, 0, len(items))
	for _, item := range items {
		label := item.LabelLang.ID
		groupName := item.GroupNameLang.ID
		if activeLang == "en" {
			label = item.LabelLang.EN
			groupName = item.GroupNameLang.EN
		}
		if label == "" {
			label = item.LabelLang.EN
		}
		if groupName == "" {
			groupName = item.GroupNameLang.EN
		}

		responses = append(responses, dto.BusinessTypeResponse{
			ID:        api.EncodeResponse(item.ID),
			Label:     label,
			GroupName: groupName,
		})
	}

	return responses, meta, nil
}
