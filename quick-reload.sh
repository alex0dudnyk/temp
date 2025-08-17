#!/bin/bash

# Quick reload script for development (rebuilds only changed containers)
echo "⚡ Quick reloading Docker containers..."

# Function to rebuild and restart a specific service
reload_service() {
    local service=$1
    echo "🔄 Reloading $service..."
    docker-compose stop $service
    docker-compose build $service
    docker-compose up -d $service
    echo "✅ $service reloaded"
}

# Check which services to reload
if [ "$1" = "backend" ]; then
    reload_service backend
elif [ "$1" = "storefront" ]; then
    reload_service storefront
elif [ "$1" = "both" ] || [ -z "$1" ]; then
    reload_service backend
    reload_service storefront
else
    echo "Usage: $0 [backend|storefront|both]"
    echo "Example: $0 backend    # Reload only backend"
    echo "Example: $0 storefront # Reload only storefront"
    echo "Example: $0 both       # Reload both (default)"
    exit 1
fi

# Wait a moment for containers to start
echo "⏳ Waiting for services to start..."
sleep 5

# Show status
echo "📋 Container status:"
docker-compose ps

echo "✅ Quick reload complete!"
echo "Frontend: http://localhost:8000"
echo "Backend: http://localhost:9000"
echo "Admin: http://localhost:9000/app"