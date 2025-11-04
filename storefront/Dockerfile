FROM node:20-alpine AS deps

WORKDIR /store

COPY package.json package-lock.json ./

RUN npm ci --legacy-peer-deps --no-audit



FROM node:20-alpine AS builder

WORKDIR /store

COPY --from=deps /store/node_modules ./node_modules
COPY . .

# Ensure Next.js has env at build-time (for middleware and client bundles)
ARG ENV_FILE=.env
COPY ${ENV_FILE} ./.env.production

RUN npm install --no-audit --legacy-peer-deps

RUN npm run build

FROM node:20-alpine AS runner

WORKDIR /store

ENV NODE_ENV=production

COPY --from=builder /store/.next ./.next
COPY --from=builder /store/public ./public
COPY --from=builder /store/node_modules ./node_modules
COPY package.json ./package.json
COPY package-lock.json ./package-lock.json

EXPOSE 8000

CMD ["npm", "run", "start"]
