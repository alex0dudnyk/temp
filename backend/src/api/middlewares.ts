import {
  MedusaNextFunction,
  MedusaRequest,
  MedusaResponse,
  authenticate,
} from "@medusajs/framework";
import { ConfigModule } from "@medusajs/framework/types";
import { parseCorsOrigins } from "@medusajs/framework/utils";
import { defineMiddlewares } from "@medusajs/medusa";
import cors from "cors";
import { adminMiddlewares } from "./admin/middlewares";
import { storeMiddlewares } from "./store/middlewares";

export default defineMiddlewares({
  routes: [
    ...adminMiddlewares,
    ...storeMiddlewares,
    // ...customAdminMiddlewares,
    {
      method: ["ALL"],
      matcher: "/customer*",
      middlewares: [
        (req: MedusaRequest, res: MedusaResponse, next: MedusaNextFunction) => {
          const configModule: ConfigModule = req.scope.resolve("configModule");
          return cors({
            origin: parseCorsOrigins(
              configModule.projectConfig.http.storeCors
            ),
            credentials: true,
          })(req, res, next);
        },
        authenticate("customer", ["session", "bearer"]),
      ],
    },
  ],
});
