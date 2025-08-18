# YourGoldik E-commerce Platform

<p align="center">
  <br>
  <br>
  <strong>YourGoldik E-commerce</strong>
  <br>
</p>

## Prerequisites

- Node 20
- Postgres 15
- Medusa 2.4
- Next.js 15

## Features

- **E-commerce Essentials**
  - Product Catalog
  - Shopping Cart
  - Checkout Process
  - User Accounts
  - Order Management

- **Advanced Features**
  - Promotions & Discounts
  - Order Editing
  - Multi-vendor Support
  - Inventory Management

## Quick Start

### Backend Setup

```bash
cd backend
cp .env.template .env
yarn install
yarn medusa db:create
yarn medusa db:migrate
yarn run seed
yarn medusa user -e admin@test.com -p supersecret -i admin
yarn dev
```

### Storefront Setup

```bash
cd storefront
cp .env.template .env.local
yarn install
yarn dev
```

### Admin Access
- URL: http://localhost:9000/app
- Email: `admin@test.com`
- Password: `supersecret`

## Development

### Update Dependencies
```bash
yarn install
```

### Database Migrations
```bash
yarn medusa db:migrate
```

## Resources

- [Medusa Documentation](https://docs.medusajs.com/)
- [Next.js Documentation](https://nextjs.org/docs)
- [Medusa GitHub](https://github.com/medusajs)

&nbsp;

## Contributors

<a href = "https://github.com/medusajs/b2b-starter-medusa/graphs/contributors">
  <img src = "https://contrib.rocks/image?repo=medusajs/b2b-starter-medusa"/>
</a>
