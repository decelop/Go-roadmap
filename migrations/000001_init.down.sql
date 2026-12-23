-- +goose Down
DROP TABLE IF EXISTS user_task_progress;
DROP TABLE IF EXISTS user_topic_progress;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS topics;
DROP TABLE IF EXISTS parts;
DROP TABLE IF EXISTS users;
