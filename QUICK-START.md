# JStore Quick Start (Stage 0–2)

## 1. Initialize Repository

```bash
mkdir jstore
cd jstore

git init
go mod init github.com/jerryboss322/jstore
```

## 2. Add Files

Copy these files from the scaffolding output:

```bash
# Core files
cp docker-compose.yml .
cp Dockerfile .
cp Makefile .
cp .env.example .
cp .gitignore .
cp go.mod .
cp go.sum .

# Documentation
cp README.md .
cp DEVELOPMENT.md .
cp create-structure.sh .
```

## 3. Create Structure

```bash
bash create-structure.sh

# Copy main.go
mkdir -p cmd/server
cp cmd-server-main.go cmd/server/main.go
```

## 4. Setup Environment

```bash
cp .env.example .env
# Optionally edit .env, but defaults work for local dev
```

## 5. Download Dependencies

```bash
go mod download
```

## 6. Start Services

```bash
make up
```

Wait for all services to be healthy.

## 7. Verify

```bash
# PostgreSQL
docker exec jstore-postgres psql -U postgres -d jstore -c "SELECT 1"

# Redis
docker exec jstore-redis redis-cli ping

# Meilisearch
curl http://localhost:7700/health

# Application
curl http://localhost:8080/health
```

All should succeed.

## 8. First Commit

```bash
git add .
git commit -m "chore: stage 0-2 infrastructure setup"
git push origin main
```

## You Now Have

✓ Docker infrastructure running
✓ PostgreSQL, Redis, Meilisearch configured
✓ Go module with all dependencies
✓ Complete folder structure
✓ Makefile for common commands
✓ Environment configuration system ready
✓ Ready for Stage 3 (Config System)

## Useful Commands

```bash
make up              # Start all services
make down            # Stop services
make logs            # Follow logs
make build           # Build app
make run             # Run locally
make migrate-up      # Run migrations (Stage 4+)
make test            # Run tests
make clean           # Clean build artifacts
```

## Next: Stage 3

When ready, build:
1. Configuration loading (`internal/config`)
2. Database connection (`internal/database`)
3. Complete schema with migrations

**Do not skip to building features yet.**

For detailed development workflow, see `DEVELOPMENT.md`.
For full project overview, see `README.md`.
