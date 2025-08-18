# Development Status

## ✅ Working
- **PostgreSQL**: Port 5432
- **Redis**: Port 6379  
- **Docker Compose**: Services start
- **Yarn 4.4.0**: Corepack configured
- **Node Dependencies**: Install on host
- **DB Connection**: localhost:5432

## ⚠️ Issues
- **Docker Containers**: esbuild/Node.js compilation issues in Alpine Linux
- **Cause**: Yarn 4.x compatibility with Alpine Linux, ARM64, esbuild

## 🛠️ Solutions

### Host Development
```bash
# Start databases
docker-compose up -d postgres redis

# Backend
cd backend
yarn install
DATABASE_URL=postgres://medusa_user:medusa_password@localhost:5432/medusa_db \
REDIS_URL=redis://localhost:6379 \
JWT_SECRET=test-secret COOKIE_SECRET=test-secret yarn dev

# Storefront (new terminal)
cd storefront  
yarn install
NEXT_PUBLIC_MEDUSA_BACKEND_URL=http://localhost:9000 yarn dev
```

### Docker (In Progress)
- Using `node:20-slim` instead of `node:20-alpine`
- Requires: `docker-compose build --no-cache`

## 🔗 Services
- **API**: http://localhost:9000
- **Admin**: http://localhost:7001  
- **Storefront**: http://localhost:8000
- **PostgreSQL**: localhost:5432 (medusa_user/medusa_password)
- **Redis**: localhost:6379

## 🚀 Quick Start
```bash
docker-compose up -d postgres redis
corepack enable
cd backend && yarn install && yarn dev
# New terminal:
cd storefront && yarn install && yarn dev
```