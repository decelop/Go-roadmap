package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
	"go-roadmap-platform/internal/domain"
)

type progressRepo struct {
	db *pgxpool.Pool
}

func NewProgressRepository(db *pgxpool.Pool) ProgressRepository {
	return &progressRepo{db: db}
}

func (r *progressRepo) MarkTopicCompleted(ctx context.Context, userID, topicID uuid.UUID) error {
	query := `
		INSERT INTO user_topic_progress (user_id, topic_id, completed, completed_at)
		VALUES ($1, $2, true, NOW())
		ON CONFLICT (user_id, topic_id) DO UPDATE SET completed = true, completed_at = NOW()`
	_, err := r.db.Exec(ctx, query, userID, topicID)
	return err
}

func (r *progressRepo) MarkTaskCompleted(ctx context.Context, userID, taskID uuid.UUID, code *string) error {
	query := `
		INSERT INTO user_task_progress (user_id, task_id, completed, solution_code, completed_at)
		VALUES ($1, $2, true, $3, NOW())
		ON CONFLICT (user_id, task_id) DO UPDATE SET completed = true, solution_code = $3, completed_at = NOW()`
	_, err := r.db.Exec(ctx, query, userID, taskID, code)
	return err
}

func (r *progressRepo) GetCompletedTopicIDs(ctx context.Context, userID uuid.UUID) (map[uuid.UUID]bool, error) {
	query := `SELECT topic_id FROM user_topic_progress WHERE user_id = $1 AND completed = true`
	rows, err := r.db.Query(ctx, query, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	result := make(map[uuid.UUID]bool)
	for rows.Next() {
		var id uuid.UUID
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		result[id] = true
	}
	return result, nil
}

func (r *progressRepo) GetCompletedTaskIDs(ctx context.Context, userID uuid.UUID) (map[uuid.UUID]bool, error) {
	query := `SELECT task_id FROM user_task_progress WHERE user_id = $1 AND completed = true`
	rows, err := r.db.Query(ctx, query, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	result := make(map[uuid.UUID]bool)
	for rows.Next() {
		var id uuid.UUID
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		result[id] = true
	}
	return result, nil
}

func (r *progressRepo) GetSummary(ctx context.Context, userID uuid.UUID) (*domain.ProgressSummary, error) {
	var totalTopics, completedTopics, totalTasks, completedTasks int

	err := r.db.QueryRow(ctx, `SELECT COUNT(*) FROM topics`).Scan(&totalTopics)
	if err != nil {
		return nil, err
	}
	err = r.db.QueryRow(ctx, `SELECT COUNT(*) FROM user_topic_progress WHERE user_id = $1 AND completed = true`, userID).Scan(&completedTopics)
	if err != nil {
		return nil, err
	}
	err = r.db.QueryRow(ctx, `SELECT COUNT(*) FROM tasks`).Scan(&totalTasks)
	if err != nil {
		return nil, err
	}
	err = r.db.QueryRow(ctx, `SELECT COUNT(*) FROM user_task_progress WHERE user_id = $1 AND completed = true`, userID).Scan(&completedTasks)
	if err != nil {
		return nil, err
	}

	percent := 0.0
	if totalTopics > 0 {
		percent = float64(completedTopics) / float64(totalTopics) * 100
	}

	return &domain.ProgressSummary{
		TotalTopics:     totalTopics,
		CompletedTopics: completedTopics,
		TotalTasks:      totalTasks,
		CompletedTasks:  completedTasks,
		Percent:         percent,
	}, nil
}
