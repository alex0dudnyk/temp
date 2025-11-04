YourGoldik - Run Book (short)

## Prerequisites
- Docker + Docker Compose v2
- `.env` files exist: `backend/.env`, `storefront/.env`, `custom-admin/.env`
- For stage: `.env.stage` files exist, TLS set up in Nginx

## 1) Development (npm run dev mode)
```bash
# 1. Infra (Postgres + Redis) – creates external network yourgoldik-net
docker compose -f docker-compose.infra.yml up -d

# 2. App services in dev profile (hot reload, npm run dev inside containers)
docker compose --profile dev up -d

# Logs
docker compose logs -f backend
```
- URLs: backend `http://localhost:9000`, storefront `http://localhost:8000`, custom-admin `http://localhost:3000`

## 2) Production (build mode) – same project (e.g., dev)
```bash
# Build + run production services (uses Dockerfile build images)
docker compose -p dev --profile prod up -d

# Logs
docker compose -p dev logs -f backend-prod
```
- URLs (by default): backend `http://localhost:9000`, storefront `http://localhost:8000`, custom-admin `http://localhost:3000`

## 3) Stage (build mode) – separate stack `stage`
```bash
# Uses docker-compose.stage.yml to avoid port/name conflicts
# Ensure backend/.env.stage, storefront/.env.stage, custom-admin/.env.stage are present

docker compose -p stage \
  -f docker-compose.yml \
  -f docker-compose.stage.yml \
  --profile prod up -d

# Logs
docker compose -p stage logs -f backend-prod
```
- Stage URLs (by override): backend `:9002`, storefront `:8002`, custom-admin `:3002`

## Useful
```bash
# List services for a project
docker compose -p <proj> ps
# Follow logs
docker compose -p <proj> logs -f <service>
```
