#!/bin/sh
set -e

echo "Running database migrations before startup..."
npx medusa db:migrate

echo "Starting Medusa server in production mode..."
exec npm run start
