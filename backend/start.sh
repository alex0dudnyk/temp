#!/bin/sh

yarn install

echo "Creating database..."
yarn medusa db:create

echo "Migrating database..."
yarn medusa db:migrate

echo "Seeding database..."
yarn seed || echo "Seeding failed, continuing..."

echo "Creating admin user..."
yarn medusa user -e admin@test.com -p supersecret -i admin

echo "Starting Medusa development server..."
yarn dev
