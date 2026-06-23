.PHONY: help up down logs ps build run test clean

help:
	@echo "JStore Development Commands"
	@echo ""
	@echo "Infrastructure:"
	@echo "  make up              - Start all containers (postgres, redis, meilisearch, app)"
	@echo "  make down            - Stop all containers"
	@echo "  make logs            - Follow Docker logs"
	@echo "  make ps              - List running containers"
	@echo ""
	@echo "Development:"
	@echo "  make build           - Build the application"
	@echo "  make run             - Run the application locally"
	@echo "  make test            - Run tests"
	@echo "  make clean           - Clean build artifacts"
	@echo ""
	@echo "Database:"
	@echo "  make migrate-up      - Run pending migrations"
	@echo "  make migrate-down    - Rollback last migration"
	@echo "  make migrate-create  - Create a new migration (use: make migrate-create NAME=create_users)"
	@echo "  make migrate-status  - Show migration status"
	@echo "  make db-reset        - Reset database (drop and recreate)"
	@echo ""

# Infrastructure commands
up:
	@echo "Starting JStore infrastructure..."
	docker compose up -d
	@echo "Waiting for services to be healthy..."
	@sleep 2
	docker compose ps

down:
	@echo "Stopping JStore infrastructure..."
	docker compose down

logs:
	docker compose logs -f

ps:
	docker compose ps

# Go commands
build:
	@echo "Building JStore..."
	go build -o tmp/jstore ./cmd/server
	@echo "Build complete: tmp/jstore"

run:
	@echo "Running JStore..."
	go run ./cmd/server

test:
	go test -v -race -coverprofile=coverage.out ./...
	go tool cover -html=coverage.out

clean:
	@echo "Cleaning build artifacts..."
	rm -rf tmp/
	rm -f coverage.out coverage.html

# Database commands
migrate-up:
	@echo "Running migrations..."
	migrate -path migrations -database "${DATABASE_URL}" up

migrate-down:
	@echo "Rolling back last migration..."
	migrate -path migrations -database "${DATABASE_URL}" down 1

migrate-create:
	@if [ -z "$(NAME)" ]; then \
		echo "Error: NAME parameter required. Usage: make migrate-create NAME=create_users"; \
		exit 1; \
	fi
	@echo "Creating migration: $(NAME)"
	migrate create -ext sql -dir migrations -seq $(NAME)

migrate-status:
	@echo "Migration status:"
	migrate -path migrations -database "${DATABASE_URL}" version

db-reset:
	@echo "Resetting database..."
	migrate -path migrations -database "${DATABASE_URL}" down -all
	migrate -path migrations -database "${DATABASE_URL}" up
	@echo "Database reset complete"

# Combined commands
dev: up
	@echo "Development environment ready"
	@echo "Application: http://localhost:8080"
	@echo "PostgreSQL: localhost:5432"
	@echo "Redis: localhost:6379"
	@echo "Meilisearch: http://localhost:7700"

fresh: down up
	@echo "Fresh environment started"
