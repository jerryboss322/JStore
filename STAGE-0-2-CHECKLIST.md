# Stage 0–2 Implementation Checklist

This checklist confirms successful completion of Stages 0–2: Foundation Infrastructure.

## Files Created

### Infrastructure Files

- [x] `docker-compose.yml` — All services (postgres, redis, meilisearch, app)
- [x] `Dockerfile` — Multi-stage Go build image
- [x] `Makefile` — Development commands
- [x] `.env.example` — Environment variable template
- [x] `.gitignore` — Git ignore rules
- [x] `go.mod` — Go module with all dependencies
- [x] `go.sum` — Go dependency lock file (placeholder)

### Project Structure

- [x] `cmd/server/main.go` — Application entry point
- [x] `internal/` — Package structure created
- [x] `web/templates/` — Template directories
- [x] `web/static/` — Static asset directories
- [x] `migrations/` — Migration directory
- [x] `docker/` — Docker utilities directory
- [x] `scripts/` — Scripts directory

### Documentation

- [x] `README.md` — Project overview and quick start
- [x] `DEVELOPMENT.md` — Development workflow guide
- [x] `STAGE-0-2-CHECKLIST.md` — This checklist

## Verification Steps

### 1. Copy Files to Repository

```bash
# In your jstore directory:
cp /path/to/outputs/docker-compose.yml .
cp /path/to/outputs/Dockerfile .
cp /path/to/outputs/Makefile .
cp /path/to/outputs/.env.example .
cp /path/to/outputs/.gitignore .
cp /path/to/outputs/go.mod .
cp /path/to/outputs/go.sum .
cp /path/to/outputs/README.md .
cp /path/to/outputs/DEVELOPMENT.md .
cp /path/to/outputs/create-structure.sh .

# Copy main.go
mkdir -p cmd/server
cp /path/to/outputs/cmd-server-main.go cmd/server/main.go
```

### 2. Create Folder Structure

```bash
bash create-structure.sh
```

Expected output:
```
Folder structure created successfully

To get started:
1. go mod download
2. make up
3. make migrate-up
```

### 3. Download Dependencies

```bash
go mod download
```

Verify:
```bash
go mod verify
# Should output: all modules verified
```

### 4. Start Infrastructure

```bash
make up
```

Expected:
```
Starting JStore infrastructure...
Waiting for services to be healthy...
CONTAINER ID   IMAGE                           STATUS
...            postgres:17-alpine               healthy
...            redis:8-alpine                   healthy
...            getmeili/meilisearch:v1.15      healthy
...            jstore:latest                    healthy
```

### 5. Verify Services

```bash
make ps
```

All four services should show as healthy:
- jstore-postgres
- jstore-redis
- jstore-meili
- jstore-app

### 6. Test Connectivity

#### PostgreSQL
```bash
make migrate-status
# Should output migration version info
```

#### Redis
```bash
docker exec jstore-redis redis-cli ping
# Should output: PONG
```

#### Meilisearch
```bash
curl http://localhost:7700/health
# Should output: {"status":"available"}
```

#### Application
```bash
curl http://localhost:8080/health
# Should output: {"status":"ok"}
```

### 7. First Commit

```bash
git add .
git commit -m "chore: stage 0-2 infrastructure setup"
git push origin main
```

## Success Criteria

**Stage 0–2 is complete when ALL of the following are true:**

- [ ] Docker containers start without errors
- [ ] PostgreSQL is healthy and reachable
- [ ] Redis is healthy and reachable
- [ ] Meilisearch is healthy and reachable
- [ ] Application health check returns OK
- [ ] Go module downloads all dependencies
- [ ] All files committed to git
- [ ] Main branch updated on GitHub

## What's NOT Included (Don't Build Yet)

❌ Authentication system
❌ Product models
❌ Database migrations (beyond .up.sql stub)
❌ GORM models
❌ HTTP handlers
❌ Templates or HTML
❌ Admin panel
❌ Meilisearch indexing
❌ Cloudflare R2 integration
❌ Email sending

These come in Stage 3+.

## Next Steps After Stage 0–2

### Stage 3: Configuration System
- Create `internal/config` package
- Load environment variables
- Configuration validation
- Fail-fast if required values missing

### Stage 4: Database Schema
- Create comprehensive SQL migrations
- Define all tables:
  - users, user_addresses
  - roles, permissions, user_roles, role_permissions
  - vendors, categories, brands
  - products, product_variants, product_images
  - wishlists, wishlist_items
- Create indexes on all searchable fields
- Apply migrations and verify

### Stage 5: Database Layer
- Create `internal/database` package
- PostgreSQL connection pooling
- Health checks
- Transaction helpers
- Close gracefully on shutdown

### Stage 6: GORM Models
- Auto-generate from schema
- Define associations
- Add validation tags

### Stage 7: Chi Router
- Create base router
- Add middleware (logger, recovery, timeout, security headers, CSRF, etc.)
- Define base routes

## Troubleshooting

### "docker: not found"
Install Docker: https://docs.docker.com/get-docker/

### "go: not found"
Install Go 1.25+: https://golang.org/dl/

### Port already in use
```bash
# Kill existing process
lsof -ti:8080 | xargs kill -9
lsof -ti:5432 | xargs kill -9
lsof -ti:6379 | xargs kill -9
lsof -ti:7700 | xargs kill -9
```

### Docker compose command not found
Update Docker Desktop or install docker-compose:
```bash
docker compose version  # Should work with modern Docker
```

### Files not downloaded
```bash
go mod tidy
go mod download
```

## Questions?

Refer to:
- `README.md` — Project overview
- `DEVELOPMENT.md` — Detailed development workflow
- Docker docs: https://docs.docker.com/
- Go docs: https://golang.org/doc/
- Chi router: https://github.com/go-chi/chi
- PostgreSQL: https://www.postgresql.org/docs/

---

**When all success criteria are met, you're ready for Stage 3.**

Do not proceed until this foundation is solid.
