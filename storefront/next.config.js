const checkEnvVariables = require("./check-env-variables")

checkEnvVariables()

/**
 * @type {import('next').NextConfig}
 */
const nextConfig = {
  allowedDevOrigins: [
    "secure-global.paytabs.com",
    "dev-gc.slife.guru",
    "stg.start-your.shop",
  ],
  reactStrictMode: true,
  devIndicators: false,
  typescript: {
    ignoreBuildErrors: true,
  },
  allowedOrigins: [
    "secure-global.paytabs.com",
    "dev-gc.slife.guru",
    "stg.start-your.shop",
  ],
  eslint: {
    // Allow production builds to succeed even if there are ESLint errors.
    ignoreDuringBuilds: true,
  },
  logging: {
    fetches: {
      fullUrl: true,
    },
  },
  images: {
    remotePatterns: [
      {
        protocol: "http",
        hostname: "localhost",
      },
      {
        protocol: "https",
        hostname: "medusa-public-images.s3.eu-west-1.amazonaws.com",
      },
      {
        protocol: "https",
        hostname: "medusa-server-testing.s3.amazonaws.com",
      },
      {
        protocol: "https",
        hostname: "medusa-server-testing.s3.us-east-1.amazonaws.com",
      },
      {
        protocol: "https",
        hostname: "github.com",
      },
      {
        protocol: "https",
        hostname: "dev-gc.slife.guru",
      },
    ],
  },
  experimental: {
    serverActions: {
      allowedOrigins: [
        "secure-global.paytabs.com",
        "dev-gc.slife.guru",
        "stg.start-your.shop",
      ],
    },
  },
}

module.exports = nextConfig
