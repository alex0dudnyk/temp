#!/bin/sh
set -e

echo "Running database migrations before startup..."
npm run migrate

echo "Starting Medusa server in production mode..."
exec npm run start
