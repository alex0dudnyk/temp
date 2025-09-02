#!/bin/sh

yarn install

echo "Checking if initial setup is needed..."
if [ ! -f ".seeded" ]; then
  echo "Running initial database setup..."

  echo "Creating database..."
  yarn medusa db:create

  echo "Migrating database..."
  yarn medusa db:migrate

  echo "Seeding database..."
  yarn seed || echo "Seeding failed, continuing..."

  echo "Creating admin user..."
  yarn medusa user -e admin@test.com -p supersecret -i admin || echo "Admin user creation failed, continuing..."

  # Create flag file to indicate seeding is complete
  touch .seeded
  echo "Initial setup completed. Seeding will be skipped on future starts."
else
  echo "Database already seeded. Skipping initial setup."
  echo "To re-run seeding, delete the .seeded file and restart."
fi

echo "Starting Medusa development server..."
yarn dev
