/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  basePath: process.env.NEXT_BASE_PATH || '/',
  images: {
    domains: [],
  },
  trailingSlash: false,
  compress: true,
};

module.exports = nextConfig;
ґ
