/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  basePath: process.env.NEXT_BASE_PATH || '',
  images: {
    domains: [],
  },
  compress: true,
  trailingSlash: true,
  skipTrailingSlashRedirect: true,
};

module.exports = nextConfig;
