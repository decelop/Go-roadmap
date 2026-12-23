package domain

import (
	"time"

	"github.com/google/uuid"
)

type Part struct {
	ID          uuid.UUID `json:"id"`
	Title       string    `json:"title"`
	OrderNum    int       `json:"order_num"`
	VideoURL    string    `json:"video_url"`
	Description string    `json:"description"`
	Topics      []Topic   `json:"topics,omitempty"`
}

type Topic struct {
	ID               uuid.UUID `json:"id"`
	PartID           uuid.UUID `json:"part_id"`
	Title            string    `json:"title"`
	VideoURL         string    `json:"video_url"`
	TimestampSeconds int       `json:"timestamp_seconds"`
	OrderNum         int       `json:"order_num"`
	Description      string    `json:"description"`
	IsPractical      bool      `json:"is_practical"`
	Tasks            []Task    `json:"tasks,omitempty"`
	Completed        bool      `json:"completed,omitempty"` // заполняется для текущего пользователя
}

type Task struct {
	ID          uuid.UUID `json:"id"`
	TopicID     uuid.UUID `json:"topic_id"`
	Title       string    `json:"title"`
	Description string    `json:"description"`
	OrderNum    int       `json:"order_num"`
	Completed   bool      `json:"completed,omitempty"`
}

type UserTopicProgress struct {
	UserID      uuid.UUID  `json:"user_id"`
	TopicID     uuid.UUID  `json:"topic_id"`
	Completed   bool       `json:"completed"`
	CompletedAt *time.Time `json:"completed_at,omitempty"`
}

type UserTaskProgress struct {
	UserID       uuid.UUID  `json:"user_id"`
	TaskID       uuid.UUID  `json:"task_id"`
	Completed    bool       `json:"completed"`
	SolutionCode *string    `json:"solution_code,omitempty"`
	CompletedAt  *time.Time `json:"completed_at,omitempty"`
}

type ProgressSummary struct {
	TotalTopics     int     `json:"total_topics"`
	CompletedTopics int     `json:"completed_topics"`
	TotalTasks      int     `json:"total_tasks"`
	CompletedTasks  int     `json:"completed_tasks"`
	Percent         float64 `json:"percent"`
}
