# product-review

Multi-service Docker Compose project: Frontend + API + MySQL + Nginx

## Architecture

| Service  | Stack         | Port | Docker container |
|----------|--------------|------|------------------|
| Frontend | Next.js 14    | 3000 | frontend-service |
| API     | Ruby on Rails 7 | 4000 | api-service |
| Database | MySQL 8       | 3306 | database-service |
| Nginx   | nginx 1.25   | 80   | nginx-proxy |

## Commands

```bash
# Start all services (local dev)
docker compose up -d --build

# Stop all services
docker compose down

# View logs
docker compose logs -f

# Start specific service
docker compose up -d api
```

## API (Ruby on Rails)

```bash
# Run Rails commands inside container
docker compose exec api rails -T                    # List tasks
docker compose exec api rails db:migrate             # Run migrations
docker compose exec api rails db:seed               # Run seed data

# Access Rails console
docker compose exec api rails c

# Build API
docker compose build api

# Restart API
docker compose restart api
```

## Domain Routing

Nginx routes by domain (configured in `nginx/nginx.conf`):
- `www.review.com` → Frontend (Next.js)
- `api.review.com` → API (Ruby on Rails)

## Environment Files

- `.env` - local dev config
- `.env.uat.example` - UAT template
- `.env.prod.example` - production template

## Key Files

- `docker-compose.yml` - local dev orchestration
- `Readme.md` - full architecture documentation