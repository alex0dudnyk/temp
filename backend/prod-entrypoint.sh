#!/bin/sh
set -e

echo "Running database migrations before startup..."
npm --version >/dev/null 2>&1

# Ensure static directory exists and seed it if it's empty (handles mounted volumes)
mkdir -p ./static
if [ -d "/server/static-seed" ] && [ "$(ls -A ./static 2>/dev/null | wc -l)" -eq 0 ]; then
  echo "Seeding static assets into ./static from /server/static-seed..."
  cp -R /server/static-seed/* ./static/ 2>/dev/null || true
fi

npx medusa db:migrate

echo "Starting Medusa server in production mode..."
exec npm run start
