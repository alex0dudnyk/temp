#!/bin/bash

# Simple script to reload Docker containers with new code
echo "🔄 Reloading Docker containers with fresh code..."

# Stop all containers
echo "⏹️  Stopping containers..."
docker-compose down

# Remove any orphaned containers and networks
echo "🧹 Cleaning up..."
docker-compose down --remove-orphans

# Rebuild containers with no cache to ensure fresh code
echo "🔨 Rebuilding containers..."
docker-compose build --no-cache

# Start containers
echo "🚀 Starting containers..."
docker-compose up -d

# Wait for containers to be ready
echo "⏳ Waiting for containers to start..."
sleep 10

# Show container status
echo "📋 Container status:"
docker-compose ps

# Show logs for quick verification
echo "📝 Recent logs:"
echo "--- Backend logs ---"
docker-compose logs backend --tail=5
echo "--- Storefront logs ---"
docker-compose logs storefront --tail=5

echo "✅ Reload complete!"
echo "Frontend: http://localhost:8000"
echo "Backend: http://localhost:9000"
echo "Admin: http://localhost:9000/app"