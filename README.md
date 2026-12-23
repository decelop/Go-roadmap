# Go Backend Roadmap Platform

Полноценная образовательная платформа для изучения Backend-разработки на языке Go.

## Что есть в проекте

### Backend (Go + Gin + PostgreSQL)
- Слоистая архитектура: domain → repository → service → handler
- Регистрация и вход (JWT access + refresh)
- Полный roadmap из 3 частей с видео и таймкодами
- Система прогресса (темы + задания)
- Запуск Go-кода прямо из браузера
- Graceful shutdown, CORS, healthcheck

### Frontend (простой, на чистом HTML/CSS/JS)
- Главная страница
- Вход / регистрация
- Страница Roadmap (раскрывающиеся части + прогресс)
- Страница темы (YouTube-видео с таймкода + Monaco Editor + задания)
- Личный кабинет со статистикой

---

## Быстрый старт (на своём компьютере)

### Требования
- Go 1.22+
- Docker + Docker Compose
- `psql` (клиент PostgreSQL)

### 1. Перейди в папку проекта
```bash
cd go-roadmap-platform
```

### 2. Подними базу данных
```bash
docker compose up -d
```
Подожди 5–10 секунд.

### 3. Примени миграции (создаст таблицы + заполнит roadmap)
```bash
psql "postgres://postgres:postgres@127.0.0.1:5433/go_roadmap?sslmode=disable" -f migrations/000001_init.up.sql
```

### 4. Настрой окружение
```bash
cp configs/config.example.env .env
```

### 5. Установи зависимости и запусти
```bash
go mod tidy
go run ./cmd/api
```

### 6. Открой в браузере
```
http://localhost:8080
```

---

## Основные страницы

| URL | Описание |
|-----|----------|
| `/` | Главная |
| `/login` | Вход и регистрация |
| `/roadmap` | Полный roadmap |
| `/topic?id=UUID` | Страница темы (видео + редактор) |
| `/dashboard` | Личный кабинет |

## API

| Метод | Путь | Описание |
|-------|------|----------|
| POST | `/api/v1/auth/register` | Регистрация |
| POST | `/api/v1/auth/login` | Вход |
| GET | `/api/v1/roadmap` | Весь roadmap |
| GET | `/api/v1/topics/:id` | Тема + задания |
| POST | `/api/v1/code/run` | Запуск Go-кода |
| POST | `/api/v1/progress/topics/:id/complete` | Отметить тему |
| POST | `/api/v1/progress/tasks/:id/complete` | Отметить задание |
| GET | `/api/v1/progress/summary` | Статистика |

---

## Структура проекта

```
go-roadmap-platform/
├── cmd/api/main.go
├── internal/
│   ├── config/
│   ├── domain/
│   ├── repository/
│   ├── service/
│   ├── handler/
│   └── middleware/
├── pkg/jwt/ + pkg/hasher/
├── migrations/
├── web/
│   ├── index.html, login.html, roadmap.html, topic.html, dashboard.html
│   └── static/css + js
├── docker-compose.yml
├── Dockerfile
├── Makefile
└── README.md
```

Удачи с проектом!
