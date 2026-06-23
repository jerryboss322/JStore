# JStore

A production-grade ecommerce platform built as a single monolithic Go application.

## Architecture Philosophy

- **Monolithic**: Single Go application, no microservices
- **Server-rendered**: Go templates for SEO and fast first page load
- **Session-based auth**: Secure cookies + Redis (not JWT)
- **Foundation-first**: Database schema locked before building features
- **Scale-ready**: Designed for 10,000+ products from day one

## Technology Stack

| Layer | Technology |
|-------|-----------|
| Language | Go 1.25+ |
| Router | Chi |
| Database | PostgreSQL |
| ORM | GORM |
| Frontend | Go Templates + HTMX + Alpine.js + TailwindCSS |
| Search | Meilisearch |
| Cache | Redis |
| Storage | Cloudflare R2 |
| Email | Resend |
| Deployment | Docker + Coolify |

## Project Structure

```
jstore/
├── cmd/
│   └── server/           # Application entry point
├── internal/
│   ├── admin/           # Admin panel handlers
│   ├── auth/            # Authentication logic
│   ├── brands/          # Brand management
│   ├── categories/      # Category management
│   ├── config/          # Configuration system
│   ├── database/        # Database connections
│   ├── emails/          # Email handling
│   ├── middleware/      # Chi middleware
│   ├── permissions/     # RBAC logic
│   ├── products/        # Product handlers
│   ├── roles/           # Role management
│   ├── search/          # Meilisearch integration
│   ├── storage/         # Cloudflare R2
│   ├── users/           # User management
│   ├── variants/        # Product variants
│   ├── vendors/         # Vendor management
│   └── wishlist/        # Wishlist handlers
├── web/
│   ├── static/          # CSS, JS, images
│   └── templates/       # Go templates
├── migrations/          # SQL migrations (golang-migrate)
├── docker/              # Docker-related files
├── scripts/             # Utility scripts
├── docker-compose.yml   # Local development services
├── Dockerfile           # Application image
├── Makefile             # Development commands
├── .env.example         # Environment template
├── go.mod               # Go module definition
└── README.md            # This file
```

## Quick Start

### Prerequisites

- Go 1.25+
- Docker & Docker Compose
- Git
- PostgreSQL Client (psql)

### 1. Initialize Project

```bash
# Clone the repository
git clone https://github.com/jerryboss322/jstore.git
cd jstore

# Create folder structure
bash create-structure.sh

# Copy environment file
cp .env.example .env

# Download Go dependencies
go mod download
```

### 2. Start Infrastructure

```bash
# Start all services (postgres, redis, meilisearch)
make up

# Verify services are healthy
make ps

# Follow logs
make logs
```

### 3. Run Migrations

```bash
# Apply all pending migrations
make migrate-up

# Verify migration status
make migrate-status
```

### 4. Run Application

```bash
# Start the development server
make run

# Or run in Docker
docker compose up -d
```

Visit http://localhost:8080/health to verify the server is running.

## Development Commands

### Infrastructure

```bash
make up              # Start all containers
make down            # Stop all containers
make logs            # Follow Docker logs
make ps              # List running containers
make fresh           # Restart everything cleanly
```

### Database

```bash
make migrate-up              # Run pending migrations
make migrate-down            # Rollback last migration
make migrate-create NAME=... # Create new migration
make migrate-status          # Show migration status
make db-reset                # Drop and recreate database
```

### Application

```bash
make build           # Build the application
make run             # Run locally (without Docker)
make test            # Run tests
make clean           # Clean build artifacts
```

## Database

PostgreSQL is the production database.

### Connecting

```bash
# From localhost
psql -h localhost -U postgres -d jstore

# From Docker container
docker exec -it jstore-postgres psql -U postgres -d jstore
```

### Migrations

All database schema changes use SQL migrations with `golang-migrate`.

**Never use GORM AutoMigrate in production.**

### Create a Migration

```bash
make migrate-create NAME=create_products
```

This generates:
- `migrations/000003_create_products.up.sql`
- `migrations/000003_create_products.down.sql`

## Redis

Stores:
- Sessions (30-day TTL with sliding expiration)
- Rate limit buckets
- Search cache
- Flash messages
- Homepage cache

## Meilisearch

Instant search for products.

- Admin updates product → PostgreSQL update → Async job queues search update
- Search failures never block product updates
- Response target: <100ms

## Environment Variables

Copy `.env.example` to `.env` and update:

```env
DATABASE_URL=postgres://postgres:postgres@postgres:5432/jstore?sslmode=disable
REDIS_URL=redis://redis:6379
MEILI_HOST=http://meilisearch:7700
MEILI_MASTER_KEY=change-me

# Phase 2+
R2_ACCOUNT_ID=
R2_ACCESS_KEY_ID=
R2_SECRET_ACCESS_KEY=
R2_BUCKET=jstore-assets
R2_PUBLIC_URL=

# Phase 4+
RESEND_API_KEY=
EMAIL_FROM=noreply@jstore.com

# Security (change in production)
SESSION_SECRET=change-me
CSRF_SECRET=change-me
```

## Development Stages

### Stage 0–2: Foundation ✓
- Docker infrastructure
- PostgreSQL, Redis, Meilisearch
- Go module and dependencies
- Makefile and scripts

### Stage 3: Configuration System
- Load environment variables
- Config validation

### Stage 4: Database Schema
- Create all tables with indexes
- RBAC structure
- Vendor-ready schema

### Stage 5: Database Layer
- Connection pooling
- Health checks
- Transaction helpers

### Stage 6: GORM Models
- Auto-generate from schema

### Stage 7: Chi Router
- Base routes and middleware

### Stage 8: Authentication
- Register, login, logout
- Session management
- Email verification

### Stage 9: RBAC
- Roles and permissions
- Middleware enforcement

### Stage 10+: Features
- Products, variants, categories
- Wishlist
- Admin panel
- Search
- Cart and checkout

## Non-Negotiable Rules

1. **No AutoMigrate in production** — Use SQL migrations
2. **No JWT** — Use session-based auth
3. **No separate frontend** — Server-rendered templates
4. **No separate backend** — Single monolithic app
5. **One product → many variants** — Never separate products per variant
6. **Store image_key only** — URLs generated server-side
7. **Index every searchable field** — Performance first
8. **RBAC from day one** — Build for permissions
9. **Async search sync** — Never block product updates for search
10. **Build for 10,000+ products** — Not for 10

## Deployment

Primary: [Coolify](https://coolify.io)

Secondary options:
- Render
- Railway
- VPS (DigitalOcean, Linode, AWS EC2)

Everything runs in Docker:

```bash
docker build -t jstore:latest .
docker compose -f docker-compose.prod.yml up -d
```

## Contributing

TBD

## License

TBD
