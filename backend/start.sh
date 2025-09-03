#!/bin/sh
echo "Waiting for database to be ready..."
sleep 10

yarn install --network-timeout 20000 || echo "Dependency install failed, continuing with existing dependencies..."


echo "Checking if initial setup is needed..."
if [ ! -f ".seeded" ]; then
  echo "Running initial database setup..."

  echo "Creating database..."
  yarn medusa db:create

  echo "Migrating database..."
  npx medusa db:migrate

  echo "Seeding database..."
  yarn seed || echo "Seeding failed, continuing..."

  echo "Creating admin user..."
  yarn medusa user -e admin@test.com -p supersecret -i admin

  # Create flag file to indicate seeding is complete
  touch .seeded
  echo "Initial setup completed. Seeding will be skipped on future starts."
else
  echo "Database already seeded. Skipping initial setup."
  echo "To re-run seeding, delete the .seeded file and restart."
fi

echo "Starting Medusa development server..."
exec npx medusa develop --host 0.0.0.0 --port 9000
