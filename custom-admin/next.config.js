/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  basePath: process.env.NEXT_PUBLIC_MEDUSA_BACKEND_URL || '/',
  images: {
    domains: [],
  },
  trailingSlash: false,
  compress: true,
};

module.exports = nextConfig;
ґ
