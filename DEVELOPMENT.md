# Development Guide

## Initial Setup

### 1. Clone and Initialize

```bash
git clone https://github.com/jerryboss322/jstore.git
cd jstore

# Create folder structure
bash create-structure.sh

# Copy environment
cp .env.example .env

# Verify Go installation
go version  # Should be 1.25+
```

### 2. Start Infrastructure

```bash
# Start all services
make up

# Wait for health checks to pass (should see 4 healthy services)
docker ps

# All should show "healthy" status:
# - jstore-postgres
# - jstore-redis
# - jstore-meili
# - jstore-app
```

### 3. Download Dependencies

```bash
go mod download
```

### 4. Start the App

Option A: Run in Docker
```bash
docker compose up -d
docker compose logs -f app
```

Option B: Run locally
```bash
export DATABASE_URL="postgres://postgres:postgres@localhost:5432/jstore?sslmode=disable"
export REDIS_URL="redis://localhost:6379"
export MEILI_HOST="http://localhost:7700"
export MEILI_MASTER_KEY="change-me"

go run ./cmd/server
```

### 5. Verify Setup

```bash
curl http://localhost:8080/health
# Should return: {"status":"ok"}
```

## Database Workflow

### Creating a Migration

```bash
# Create a new migration
make migrate-create NAME=create_products

# This generates:
# migrations/000003_create_products.up.sql
# migrations/000003_create_products.down.sql
```

### Writing Migrations

**migrations/000003_create_products.up.sql**:
```sql
CREATE TABLE products (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_products_name ON products(name);
```

**migrations/000003_create_products.down.sql**:
```sql
DROP TABLE IF EXISTS products;
```

### Applying Migrations

```bash
# Run all pending migrations
make migrate-up

# Check status
make migrate-status

# Rollback last migration
make migrate-down

# Reset everything
make db-reset
```

### Connecting to Database

```bash
# Via psql
psql -h localhost -U postgres -d jstore

# Via Docker
docker exec -it jstore-postgres psql -U postgres -d jstore
```

## Go Development

### Project Layout

```
internal/
├── config/      # Configuration loading (Stage 3)
├── database/    # DB connection, pooling (Stage 5)
├── auth/        # Auth logic (Stage 8)
├── products/    # Product handlers (Stage 12)
└── ...
```

### Adding a New Package

1. Create folder under `internal/`
2. Create `model.go` (GORM models)
3. Create `handler.go` (HTTP handlers)
4. Create `service.go` (business logic)
5. Create `repository.go` (database queries)

Example:

```
internal/products/
├── model.go       # type Product struct
├── handler.go     # func (h *Handler) ListProducts()
├── service.go     # func (s *Service) GetProduct()
└── repository.go  # func (r *Repo) FindByID()
```

### Working with GORM

```go
import "gorm.io/gorm"

// Define model
type Product struct {
  ID    uint
  Name  string
  Price decimal.Decimal
}

// Query
var products []Product
db.Where("price > ?", 100).Find(&products)

// Create
db.Create(&Product{Name: "iPhone", Price: 999})

// Update
db.Model(&product).Update("price", 899)

// Delete
db.Delete(&product)
```

### Adding Routes

```go
// router.go
func SetupRoutes(r *chi.Mux) {
  r.Get("/products", ListProducts)
  r.Get("/products/{id}", GetProduct)
  r.Post("/products", CreateProduct)
}
```

## Testing

```bash
# Run all tests
make test

# Run specific test
go test -v ./internal/products

# Run with coverage
go test -cover ./...

# View coverage HTML
go tool cover -html=coverage.out
```

## Docker Development

### Building the Docker Image

```bash
docker build -t jstore:latest .
```

### Running in Docker

```bash
docker compose up -d
```

### Viewing Logs

```bash
# All services
make logs

# Specific service
docker compose logs app
docker compose logs postgres
docker compose logs redis
docker compose logs meilisearch
```

### Stopping Services

```bash
# Stop (preserves volumes)
make down

# Remove everything (fresh start)
docker compose down -v
```

## Troubleshooting

### "database connection refused"

```bash
# Check PostgreSQL is healthy
docker ps | grep postgres

# Check logs
docker compose logs postgres

# Manually test connection
docker exec jstore-postgres psql -U postgres -d jstore
```

### "redis: connection refused"

```bash
docker exec jstore-redis redis-cli ping
# Should return: PONG
```

### "Cannot connect to Meilisearch"

```bash
curl http://localhost:7700/health
# Should return: {"status":"available"}
```

### Migrations not applying

```bash
# Check migration status
make migrate-status

# Verify migrations folder exists
ls -la migrations/

# Check DATABASE_URL is set
echo $DATABASE_URL
```

### Port already in use

```bash
# Kill process on port 8080
lsof -ti:8080 | xargs kill -9

# Or use different port
PORT=8081 go run ./cmd/server
```

## Git Workflow

### Initial Commit (Stage 0–2)

```bash
git add .
git commit -m "chore: stage 0-2 infrastructure setup"
git push origin main
```

### Subsequent Commits

```bash
# Create branch for feature
git checkout -b feature/auth-system

# Make changes, test, commit
git commit -m "feat: implement session-based authentication"

# Push and create PR
git push origin feature/auth-system
```

## Environment Variables

For local development, copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Don't commit `.env` to git. It's in `.gitignore`.

## Performance Tips

1. **Always create indexes** on searchable fields
2. **Use connection pooling** for PostgreSQL
3. **Cache frequently accessed data** in Redis
4. **Async search sync** — never block for Meilisearch
5. **Profile before optimizing** — use pprof

## Next Steps

After Stage 0–2 is complete:

1. **Stage 3**: Implement config loading system
2. **Stage 4**: Create complete database schema with indexes
3. **Stage 5**: Build database connection layer
4. **Stage 6**: Generate GORM models
5. **Stage 7**: Setup Chi router with middleware

**Do not skip ahead.** Foundation must be solid.
