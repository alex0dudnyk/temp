import {
  AuthenticatedMedusaRequest,
  ConfigModule,
  MedusaNextFunction,
  MedusaRequest,
  MedusaResponse,
  authenticate,
  validateAndTransformBody,
  validateAndTransformQuery
} from "@medusajs/framework";
import { ContainerRegistrationKeys, parseCorsOrigins } from "@medusajs/framework/utils";
import { MiddlewareRoute } from "@medusajs/medusa";
import { createFindParams } from "@medusajs/medusa/api/utils/validators";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";
import cors from "cors";
import { listOrdersTransformQueryConfig, retrieveOrderTransformQueryConfig } from "./orders/query-config";
import { GetVendorOrdersParams } from "./orders/validators";
import { UpdateVendorSocialLinks } from "./social-links/validators";
import { VendorProductListParams, VendorVariantListParams } from "./variants/validators";

const authenticateVendor = [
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
];

const parseSalesChannelId = (req: MedusaRequest, res: MedusaResponse, next: MedusaNextFunction) => {
  if (!(req as AuthenticatedMedusaRequestWithSalesChannelId).salesChannelId) {
    const salesChannelId = (req as any)?.publishable_key_context?.sales_channel_ids?.[0];

    if (!salesChannelId) {
      return res.status(401).json({ message: "No sales channel id found in publishable key context" });
    }

    (req as AuthenticatedMedusaRequestWithSalesChannelId).salesChannelId = salesChannelId;
  }

  next();
}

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
      ],
    },
    {
      method: ["GET"],
      matcher: "/store/vendor/*",
      middlewares: [
        parseSalesChannelId,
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
      method: ["POST"],
      matcher: "/store/vendor/products/:id/nonvisible",
      middlewares: [
        ...authenticateVendor,
      ],
    },
    {
      method: ["POST"],
      matcher: "/store/vendor/products/:id/outofstock",
      middlewares: [...authenticateVendor],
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
      method: ["POST"],
      matcher: "/store/vendor/variants/:id/nonvisible",
      middlewares: [...authenticateVendor],
    },
    {
      method: ["POST"],
      matcher: "/store/vendor/variants/:id/outofstock",
      middlewares: [...authenticateVendor],
    },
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
          GetVendorOrdersParams,
          listOrdersTransformQueryConfig,
        ),
      ],
    },
    {
      method: ["GET"],
      matcher: "/store/vendor/orders/:id",
      middlewares: [
        validateAndTransformQuery(
          GetVendorOrdersParams,
          retrieveOrderTransformQueryConfig,
        ),
      ],
    },
    /*******************  social-links *******************/
    {
      method: ["PUT"],
      matcher: "/store/vendor/social-links",
      middlewares: [
        ...authenticateVendor,
        validateAndTransformBody(UpdateVendorSocialLinks),
      ],
    },
];
