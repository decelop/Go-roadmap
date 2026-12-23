package service

import (
	"context"

	"github.com/google/uuid"
	"go-roadmap-platform/internal/domain"
	"go-roadmap-platform/internal/repository"
)

type ProgressService struct {
	progress repository.ProgressRepository
}

func NewProgressService(progress repository.ProgressRepository) *ProgressService {
	return &ProgressService{progress: progress}
}

func (s *ProgressService) CompleteTopic(ctx context.Context, userID, topicID uuid.UUID) error {
	return s.progress.MarkTopicCompleted(ctx, userID, topicID)
}

func (s *ProgressService) CompleteTask(ctx context.Context, userID, taskID uuid.UUID, code *string) error {
	return s.progress.MarkTaskCompleted(ctx, userID, taskID, code)
}

func (s *ProgressService) GetSummary(ctx context.Context, userID uuid.UUID) (*domain.ProgressSummary, error) {
	return s.progress.GetSummary(ctx, userID)
}
