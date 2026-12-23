package service

import (
	"context"

	"github.com/google/uuid"
	"go-roadmap-platform/internal/domain"
	"go-roadmap-platform/internal/repository"
)

type RoadmapService struct {
	roadmap  repository.RoadmapRepository
	progress repository.ProgressRepository
}

func NewRoadmapService(roadmap repository.RoadmapRepository, progress repository.ProgressRepository) *RoadmapService {
	return &RoadmapService{roadmap: roadmap, progress: progress}
}

func (s *RoadmapService) GetFullRoadmap(ctx context.Context, userID *uuid.UUID) ([]domain.Part, error) {
	parts, err := s.roadmap.GetAllPartsWithTopics(ctx)
	if err != nil {
		return nil, err
	}

	if userID != nil {
		completed, err := s.progress.GetCompletedTopicIDs(ctx, *userID)
		if err != nil {
			return nil, err
		}
		for i := range parts {
			for j := range parts[i].Topics {
				if completed[parts[i].Topics[j].ID] {
					parts[i].Topics[j].Completed = true
				}
			}
		}
	}
	return parts, nil
}

func (s *RoadmapService) GetTopic(ctx context.Context, topicID uuid.UUID, userID *uuid.UUID) (*domain.Topic, error) {
	topic, err := s.roadmap.GetTopicByID(ctx, topicID)
	if err != nil {
		return nil, err
	}

	tasks, err := s.roadmap.GetTasksByTopicID(ctx, topicID)
	if err != nil {
		return nil, err
	}
	topic.Tasks = tasks

	if userID != nil {
		completedTopics, _ := s.progress.GetCompletedTopicIDs(ctx, *userID)
		if completedTopics[topic.ID] {
			topic.Completed = true
		}
		completedTasks, _ := s.progress.GetCompletedTaskIDs(ctx, *userID)
		for i := range topic.Tasks {
			if completedTasks[topic.Tasks[i].ID] {
				topic.Tasks[i].Completed = true
			}
		}
	}
	return topic, nil
}
