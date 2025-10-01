import {
  AuthenticatedMedusaRequest,
  ConfigModule,
  MedusaNextFunction,
  MedusaRequest,
  MedusaResponse,
  authenticate,
  validateAndTransformQuery
} from "@medusajs/framework";
import { ContainerRegistrationKeys, parseCorsOrigins } from "@medusajs/framework/utils";
import { MiddlewareRoute } from "@medusajs/medusa";
import { createFindParams } from "@medusajs/medusa/api/utils/validators";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";
import cors from "cors";
import { VendorProductListParams, VendorVariantListParams } from "./variants/validators";

export const vendorProductsMiddlewares: MiddlewareRoute[] = [
    {
      method: ["ALL"],
      matcher: "/store/vendor*",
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
        async (req: AuthenticatedMedusaRequest, res: MedusaResponse, next: MedusaNextFunction) => {
          const customerId = req.auth_context?.actor_id as string | undefined;
          if (!customerId) {
            return res.status(401).json({ message: "Unauthorized" });
          }

          const query = req.scope.resolve(
            ContainerRegistrationKeys.QUERY
          );

          const { data: scLinks } = await query.graph({
            entity: "sales_channel_customer",
            fields: ["sales_channel_id"],
            filters: { customer_id: customerId },
          });

          if (!scLinks?.length) {
            return res
              .status(403)
              .json({ message: "Customer is not linked to a sales channel" });
          }

          const salesChannelId = scLinks[0].sales_channel_id as string;

          (req as AuthenticatedMedusaRequestWithSalesChannelId).salesChannelId = salesChannelId;

          next();
        },
      ],
    },
    /*******************  products *******************/
    {
      method: ["GET"],
      matcher: "/store/vendor/products",
      middlewares: [
        validateAndTransformQuery(
          createFindParams(),
          {},
        ),
      ],
    },
    {
      method: ["GET"],
      matcher: "/store/vendor/products/nonvisible",
      middlewares: [
        validateAndTransformQuery(
          VendorProductListParams,
          {},
        ),
      ],
    },
    {
      method: ["GET"],
      matcher: "/store/vendor/products/outofstock",
      middlewares: [
        validateAndTransformQuery(
          VendorProductListParams,
          {},
        ),
      ],
    },
    {
      method: ["GET"],
      matcher: "/store/vendor/products/:id",
      middlewares: [
        validateAndTransformQuery(
          createFindParams(),
          {},
        ),
      ],
    },
    /*******************  variants *******************/
    {
      method: ["GET"],
      matcher: "/store/vendor/variants/outofstock",
      middlewares: [
        validateAndTransformQuery(
          VendorVariantListParams,
          {},
        ),
      ],
    },
    {
      method: ["GET"],
      matcher: "/store/vendor/variants/nonvisible",
      middlewares: [
        validateAndTransformQuery(
          VendorVariantListParams,
          {},
        ),
      ],
    },
    /*******************  orders *******************/
    {
      method: ["GET"],
      matcher: "/store/vendor/orders",
      middlewares: [
        validateAndTransformQuery(
          createFindParams(),
          {},
        ),
      ],
    },
    {
      method: ["GET"],
      matcher: "/store/vendor/orders/:id",
      middlewares: [
        validateAndTransformQuery(
          createFindParams(),
          {},
        ),
      ],
    },
];
