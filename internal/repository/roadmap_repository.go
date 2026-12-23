package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
	"go-roadmap-platform/internal/domain"
)

type roadmapRepo struct {
	db *pgxpool.Pool
}

func NewRoadmapRepository(db *pgxpool.Pool) RoadmapRepository {
	return &roadmapRepo{db: db}
}

func (r *roadmapRepo) GetAllPartsWithTopics(ctx context.Context) ([]domain.Part, error) {
	// Получаем части
	partsQuery := `SELECT id, title, order_num, video_url, description FROM parts ORDER BY order_num`
	rows, err := r.db.Query(ctx, partsQuery)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var parts []domain.Part
	// Сначала собираем все части, потом строим map —
	// нельзя брать указатели на элементы слайса во время append (переаллокация ломает указатели)
	for rows.Next() {
		var p domain.Part
		if err := rows.Scan(&p.ID, &p.Title, &p.OrderNum, &p.VideoURL, &p.Description); err != nil {
			return nil, err
		}
		p.Topics = []domain.Topic{}
		parts = append(parts, p)
	}

	partMap := make(map[uuid.UUID]*domain.Part, len(parts))
	for i := range parts {
		partMap[parts[i].ID] = &parts[i]
	}

	// Получаем темы
	topicsQuery := `
		SELECT id, part_id, title, video_url, timestamp_seconds, order_num, description, is_practical
		FROM topics ORDER BY order_num`
	tRows, err := r.db.Query(ctx, topicsQuery)
	if err != nil {
		return nil, err
	}
	defer tRows.Close()

	for tRows.Next() {
		var t domain.Topic
		if err := tRows.Scan(&t.ID, &t.PartID, &t.Title, &t.VideoURL, &t.TimestampSeconds,
			&t.OrderNum, &t.Description, &t.IsPractical); err != nil {
			return nil, err
		}
		if part, ok := partMap[t.PartID]; ok {
			part.Topics = append(part.Topics, t)
		}
	}

	return parts, nil
}

func (r *roadmapRepo) GetTopicByID(ctx context.Context, id uuid.UUID) (*domain.Topic, error) {
	query := `
		SELECT id, part_id, title, video_url, timestamp_seconds, order_num, description, is_practical
		FROM topics WHERE id = $1`
	t := &domain.Topic{}
	err := r.db.QueryRow(ctx, query, id).Scan(
		&t.ID, &t.PartID, &t.Title, &t.VideoURL, &t.TimestampSeconds,
		&t.OrderNum, &t.Description, &t.IsPractical,
	)
	if err != nil {
		return nil, err
	}
	return t, nil
}

func (r *roadmapRepo) GetTasksByTopicID(ctx context.Context, topicID uuid.UUID) ([]domain.Task, error) {
	query := `SELECT id, topic_id, title, description, order_num FROM tasks WHERE topic_id = $1 ORDER BY order_num`
	rows, err := r.db.Query(ctx, query, topicID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var tasks []domain.Task
	for rows.Next() {
		var t domain.Task
		if err := rows.Scan(&t.ID, &t.TopicID, &t.Title, &t.Description, &t.OrderNum); err != nil {
			return nil, err
		}
		tasks = append(tasks, t)
	}
	return tasks, nil
}
