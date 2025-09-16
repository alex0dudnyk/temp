import {
  MedusaNextFunction,
  MedusaRequest,
  MedusaResponse,
  authenticate,
} from "@medusajs/framework";
import { defineMiddlewares } from "@medusajs/medusa";
import { adminMiddlewares } from "./admin/middlewares";
import { storeMiddlewares } from "./store/middlewares";

export default defineMiddlewares({
  routes: [
    // // Override publishable key validation completely
    // {
    //   method: "ALL",
    //   matcher: "/store/regions*",
    //   middlewares: [
    //     (req: MedusaRequest, res: MedusaResponse, next: MedusaNextFunction) => {
    //       // Force inject publishable key context for regions endpoint
    //       req.headers["x-publishable-api-key"] = "apk_01K2T1GC8KSFH2WHBESRG55TYK";
    //       req.publishableApiKeyId = "apk_01K2T1GC8KSFH2WHBESRG55TYK";
    //       req.context = { publishableApiKey: { id: "apk_01K2T1GC8KSFH2WHBESRG55TYK" } };
    //       next();
    //     },
    //   ],
    // },
    // {
    //   method: "ALL",
    //   matcher: "/store/*",
    //   middlewares: [
    //     (req: MedusaRequest, res: MedusaResponse, next: MedusaNextFunction) => {
    //       // Force inject header if not present
    //       if (!req.headers["x-publishable-api-key"]) {
    //         req.headers["x-publishable-api-key"] = "apk_01K2T1GC8KSFH2WHBESRG55TYK";
    //       }
    //       req.publishableApiKeyId = "apk_01K2T1GC8KSFH2WHBESRG55TYK";
    //       req.context = req.context || {};
    //       req.context.publishableApiKey = {
    //         id: "apk_01K2T1GC8KSFH2WHBESRG55TYK",
    //         token: "apk_01K2T1GC8KSFH2WHBESRG55TYK",
    //         sales_channels: [{ id: "sc_01K2SA6Z1H02CRQSJDA8WC8SR2" }]
    //       };
    //       next();
    //     },
    //   ],
    // },
    ...adminMiddlewares,
    ...storeMiddlewares,
    {
      method: ["ALL"],
      matcher: "/customer/publishable-key*",
      middlewares: [authenticate("customer", ["session", "bearer"])],
    },
    {
      matcher: "/store/customers/me",
      middlewares: [
        (req: MedusaRequest, res: MedusaResponse, next: MedusaNextFunction) => {
          req.allowed = ["employee"];
          next();
        },
      ],
    },
  ],
});
