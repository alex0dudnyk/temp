FROM node:20-slim AS base

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    make \
    g++ \
    libcairo2-dev \
    libjpeg-dev \
    libpango1.0-dev \
    libgif-dev \
    build-essential \
    libvips-dev \
    pkg-config \
    dos2unix \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /server

FROM base AS dependencies

COPY package.json ./
COPY package-lock.json ./

# Install all dependencies (including dev) so the build can load TS config
RUN npm i --legacy-peer-deps --no-audit && npm dedupe --legacy-peer-deps

FROM dependencies AS builder

COPY . .

# Allow selecting which env file to use at build time
ARG ENV_FILE=.env
COPY ${ENV_FILE} ./.env

RUN npm run build

FROM node:20-slim AS runner

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    libvips-dev \
    dos2unix \
    && rm -rf /var/lib/apt/lists/*

# Run the app from the Medusa build output as per docs
# https://docs.medusajs.com/learn/build#build-output
WORKDIR /server/.medusa/server

ENV NODE_ENV=production

# Copy the compiled build output
COPY --from=builder /server/.medusa/server ./

# Copy static assets expected at runtime (config may refer to process.cwd()/static)
COPY --from=builder /server/static /server/static-seed

# Copy environment file into production env file inside the built directory
COPY --from=builder /server/.env ./.env.production

# Ensure NODE_ENV=production is present inside .env.production
RUN (grep -q '^NODE_ENV=' .env.production && sed -i "s/^NODE_ENV=.*/NODE_ENV=production/" .env.production) || echo 'NODE_ENV=production' >> .env.production

# Install only production dependencies for the built app
RUN npm i --omit=dev --no-audit && npm dedupe

# Copy and prepare entrypoint inside the built directory
COPY prod-entrypoint.sh ./prod-entrypoint.sh
RUN dos2unix ./prod-entrypoint.sh && chmod +x ./prod-entrypoint.sh

EXPOSE 9000 7001

ENTRYPOINT ["./prod-entrypoint.sh"]
