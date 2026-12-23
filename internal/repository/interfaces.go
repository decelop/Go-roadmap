package repository

import (
	"context"

	"github.com/google/uuid"
	"go-roadmap-platform/internal/domain"
)

type UserRepository interface {
	Create(ctx context.Context, user *domain.User) error
	GetByEmail(ctx context.Context, email string) (*domain.User, error)
	GetByID(ctx context.Context, id uuid.UUID) (*domain.User, error)
}

type RoadmapRepository interface {
	GetAllPartsWithTopics(ctx context.Context) ([]domain.Part, error)
	GetTopicByID(ctx context.Context, id uuid.UUID) (*domain.Topic, error)
	GetTasksByTopicID(ctx context.Context, topicID uuid.UUID) ([]domain.Task, error)
}

type ProgressRepository interface {
	MarkTopicCompleted(ctx context.Context, userID, topicID uuid.UUID) error
	MarkTaskCompleted(ctx context.Context, userID, taskID uuid.UUID, code *string) error
	GetCompletedTopicIDs(ctx context.Context, userID uuid.UUID) (map[uuid.UUID]bool, error)
	GetCompletedTaskIDs(ctx context.Context, userID uuid.UUID) (map[uuid.UUID]bool, error)
	GetSummary(ctx context.Context, userID uuid.UUID) (*domain.ProgressSummary, error)
}
