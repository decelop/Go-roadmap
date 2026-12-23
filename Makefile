.PHONY: run deps migrate-up migrate-down docker-up docker-down migrate-up-host

deps:
	go mod tidy
	go mod download

run:
	go run ./cmd/api

docker-up:
	docker compose up -d

docker-down:
	docker compose down

# Миграции через контейнер — без конфликта портов с локальным Postgres
migrate-up:
	docker exec -i go_roadmap_db psql -U postgres -d go_roadmap < migrations/000001_init.up.sql

migrate-down:
	docker exec -i go_roadmap_db psql -U postgres -d go_roadmap < migrations/000001_init.down.sql

migrate-up-host:
	psql "postgres://postgres:postgres@127.0.0.1:5433/go_roadmap?sslmode=disable" -f migrations/000001_init.up.sql
