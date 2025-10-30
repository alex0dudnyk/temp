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

RUN npm ci --omit=dev

FROM dependencies AS builder

COPY . .

RUN npm run build

FROM node:20-slim AS runner

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    libvips-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /server

ENV NODE_ENV=production

COPY --from=dependencies /server/node_modules ./node_modules
COPY --from=builder /server/dist ./dist
COPY --from=builder /server/static ./static
COPY package.json ./package.json
COPY package-lock.json ./package-lock.json
COPY medusa-config.ts ./medusa-config.ts
COPY start-server.js ./start-server.js
COPY prod-entrypoint.sh ./prod-entrypoint.sh

RUN dos2unix prod-entrypoint.sh && chmod +x prod-entrypoint.sh

EXPOSE 9000 7001

ENTRYPOINT ["./prod-entrypoint.sh"]
