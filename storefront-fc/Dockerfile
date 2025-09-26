FROM node:20-alpine

WORKDIR /store

COPY package.json yarn.lock .yarnrc.yml ./

RUN corepack enable && yarn install

COPY . .

EXPOSE 8000

CMD ["yarn", "dev"]
