# Development Guide

## 🚀 Quick Start
```bash
./dev-setup.sh
```

## 🔗 Services
- **Admin**: http://localhost:7001
- **Storefront**: http://localhost:8000
- **API**: http://localhost:9000
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379

## 🛠 Core Services
- **postgres**: PostgreSQL 16
- **redis**: Redis 7
- **backend**: Medusa (Node.js)
- **storefront**: Next.js

## ⚙️ Admin Tools
```bash
docker-compose --profile admin-tools up -d
```
- **pgAdmin**: http://localhost:5050 (admin@medusa.local/admin)
- **Redis Commander**: http://localhost:8081 (admin/admin)

## 🔧 Commands

### Development
```bash
# Start services
docker-compose up -d

# View logs
docker-compose logs -f [service]

# Run migrations
docker-compose exec backend yarn medusa migrations run

# Seed DB
docker-compose exec backend yarn seed

# Access shell
docker-compose exec [service] sh
```

### Cleanup
```bash
# Stop services
docker-compose down

# Remove volumes (⚠️ deletes data)
docker-compose down -v

# Cleanup images
docker system prune -f
```

## 🔌 Ports
- 5432: PostgreSQL
- 6379: Redis
- 7001: Admin
- 8000: Storefront
- 9000: API
- 5050: pgAdmin (opt)
- 8081: Redis Commander (opt)

## 🐛 Troubleshooting

### Services not starting
1. Check Docker: `docker info`
2. Check ports: `docker-compose ps`
3. View logs: `docker-compose logs [service]`

### DB Issues
1. Check logs: `docker-compose logs postgres`
2. Test connection: `docker-compose exec postgres pg_isready -U medusa_user`
3. Verify `.env` settings

## 🏗 Production Notes
1. Use production Dockerfiles
2. Use managed databases
3. Implement secrets management
4. Add reverse proxy
5. Configure monitoring