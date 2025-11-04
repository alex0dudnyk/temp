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
# 3.1 Self-contained stage infra (Postgres 15432, Redis 16379, own network)
docker compose -p stage-infra -f docker-compose.infra.stage.yml up -d

# 3.2 Stage app services (use stage envs and stage ports)
docker compose -p stage \
  -f docker-compose.yml \
  -f docker-compose.stage.yml \
  --profile prod up -d

# Logs
docker compose -p stage logs -f backend-prod
```
- Stage URLs (by override): backend `:9002`, storefront `:8002`, custom-admin `:3002`
- Stage infra network: `yourgoldik-stage-net` (created automatically by the self-contained stage infra)
- If the network was created manually and you see warnings — remove it and bring infra up again:
  - `docker network rm yourgoldik-stage-net`
  - `docker compose -p stage-infra -f docker-compose.infra.stage.yml up -d`
- Expected internal addresses for the stage backend (inside the Docker network):
  - `DATABASE_URL=postgres://medusa_user:medusa_password@stage-medusa-postgres:5432/medusa_db`
  - `REDIS_URL=redis://:redis_secure_password3333@stage-medusa-redis:6379`

## Useful
```bash
# List services for a project
docker compose -p <proj> ps
# Follow logs
docker compose -p <proj> logs -f <service>
```
