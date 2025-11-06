#!/bin/sh
set -e

echo "Installing dependencies..."
npm install --legacy-peer-deps --no-audit || echo "Dependency install failed, continuing with existing dependencies..."

echo "Ensuring database exists..."
npm run db:create || echo "Database already exists."

echo "Running migrations..."
npm run migrate

echo "Starting Medusa development server..."
exec npm run dev:docker
