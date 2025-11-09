import { ConfigModule, MedusaNextFunction, MedusaRequest, MedusaResponse, authenticate } from "@medusajs/framework";
import { parseCorsOrigins } from "@medusajs/framework/utils";
import { MiddlewareRoute } from "@medusajs/medusa";
import cors from "cors";

export const customerMiddlewares: MiddlewareRoute[] = [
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
];
