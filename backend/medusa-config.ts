import { Modules, defineConfig, loadEnv } from "@medusajs/framework/utils";
import { APPROVAL_MODULE } from "./src/modules/approval";
import { COMPANY_MODULE } from "./src/modules/company";
import { PRICE_HISTORY_MODULE } from "./src/modules/price-history";
import { QUOTE_MODULE } from "./src/modules/quote";
import { VENDOR_MODULE } from "./src/modules/vendor";

loadEnv(process.env.NODE_ENV!, process.cwd());

module.exports = defineConfig({
  projectConfig: {
    databaseUrl: process.env.DATABASE_URL,
    redisUrl: process.env.REDIS_URL,
    // Disable SSL when connecting inside local Docker network
    databaseDriverOptions: {
      ssl: false,
      sslmode: "disable",
    },
    http: {
      storeCors: process.env.STORE_CORS!,
      adminCors: process.env.ADMIN_CORS!,
      authCors: process.env.AUTH_CORS!,
      jwtSecret: process.env.JWT_SECRET || "supersecret",
      cookieSecret: process.env.COOKIE_SECRET || "supersecret",
    },
  },
  admin: {
    disable: false,
    vite: () => ({
      server: {
        allowedHosts: (process.env.MEDUSA_ALLOWED_HOSTS || "")
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean),
      },
      resolve: {
        alias: {
          "@": require("path").resolve(__dirname, "./src/admin"),
        },
      },
      optimizeDeps: {
        include: ["@medusajs/ui", "@medusajs/icons"],
      },
    }),
  },
  modules: {
    [Modules.FILE]: {
      resolve: "@medusajs/file",
      options: {
        providers: [
          {
            resolve: "@medusajs/file-local",
            id: "local",
            options: {
              backend_url: (process.env.MEDUSA_BACKEND_URL || "http://localhost:9000").replace(/\/$/, "") + "/static",
              upload_dir: require("path").join(process.cwd(), "static"),
              private_upload_dir: require("path").join(process.cwd(), "static"),
            },
          },
        ],
      },
    },
    [VENDOR_MODULE]: {
      resolve: "./modules/vendor",
    },
    [COMPANY_MODULE]: {
      resolve: "./modules/company",
    },
    [QUOTE_MODULE]: {
      resolve: "./modules/quote",
    },
    [APPROVAL_MODULE]: {
      resolve: "./modules/approval",
    },
    [PRICE_HISTORY_MODULE]: {
      resolve: "./modules/price-history",
    },
    [Modules.CACHE]: {
      resolve: "@medusajs/medusa/cache-redis",
      options: {
        redisUrl: process.env.REDIS_URL,
      },
    },
    [Modules.LOCKING]: {
      resolve: "@medusajs/medusa/locking",
      options: {
        providers: [
          {
            resolve: "@medusajs/medusa/locking-redis",
            id: "locking-redis",
            is_default: true,
            options: {
              redisUrl: process.env.REDIS_URL,
            },
          },
        ],
      },
    },
    [Modules.EVENT_BUS]: {
      resolve: "@medusajs/medusa/event-bus-redis",
      options: {
        redisUrl: process.env.REDIS_URL,
      },
    },
    [Modules.WORKFLOW_ENGINE]: {
      resolve: "@medusajs/medusa/workflow-engine-redis",
      options: {
        redis: {
          url: process.env.REDIS_URL,
        },
      },
    },
    [Modules.PAYMENT]: {
      resolve: "@medusajs/medusa/payment",
      options: {
        providers: [
          {
            resolve: "@medusajs/medusa/payment-stripe",
            id: "stripe",
            options: {
              apiKey: process.env.STRIPE_API_KEY,
              webhookSecret: process.env.STRIPE_WEBHOOK_SECRET,
              capture: true
            },
          },
          {
            resolve: "./src/modules/paytabs",
            id: "paytabs",
            options: {
              profileId: process.env.PAYTABS_PROFILE_ID,
              serverKey: process.env.PAYTABS_SERVER_KEY,
              clientKey: process.env.PAYTABS_CLIENT_KEY,
              region: process.env.PAYTABS_REGION || "GLOBAL",
              mode: process.env.PAYTABS_MODE || "sandbox",
              domain: process.env.MEDUSA_BACKEND_URL?.replace("http://", "").replace("https://", ""),
              defaultSignatureKey: process.env.PAYTABS_DEFAULT_SIGNATURE_KEY,
              returnUrl: process.env.MEDUSA_BACKEND_URL + "/api/capture-payment",
            },
          },
        ],
      },
    },
    [Modules.NOTIFICATION]: {
      resolve: "@medusajs/medusa/notification",
      options: {
        providers: [
          {
            resolve: "@medusajs/medusa/notification-sendgrid",
            id: "sendgrid",
            options: {
              channels: ["email"],
              api_key: process.env.SENDGRID_API_KEY,
              from: process.env.SENDGRID_FROM,
            },
          },
        ],
      },
    },
    [Modules.INDEX]: {
      resolve: "@medusajs/index",
    }
  },
});
