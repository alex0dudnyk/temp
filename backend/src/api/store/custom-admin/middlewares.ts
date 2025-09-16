import { authenticate, validateAndTransformQuery } from "@medusajs/framework";
import { MiddlewareRoute } from "@medusajs/medusa";
import { listOrdersQueryConfig, listProductsQueryConfig, listVariantsQueryConfig, retrieveOrderQueryConfig, retrieveProductQueryConfig, retrieveVariantQueryConfig } from "./query-config";
import { GetListParams } from "./validators";

export const storeCustomAdminMiddlewares: MiddlewareRoute[] = [
  {
    method: ["ALL"],
    matcher: "/store/custom-admin*",
    middlewares: [authenticate("customer", ["session", "bearer"])],
  },
  {
    method: ["GET"],
    matcher: "/store/custom-admin/variants",
    middlewares: [
      validateAndTransformQuery(GetListParams as any, listVariantsQueryConfig as any),
    ],
  },
  {
    method: ["GET"],
    matcher: "/store/custom-admin/variants/:id",
    middlewares: [
      validateAndTransformQuery(GetListParams as any, retrieveVariantQueryConfig as any),
    ],
  },
  {
    method: ["GET"],
    matcher: "/store/custom-admin/products",
    middlewares: [validateAndTransformQuery(GetListParams as any, listProductsQueryConfig as any)],
  },
  {
    method: ["GET"],
    matcher: "/store/custom-admin/products/:id",
    middlewares: [validateAndTransformQuery(GetListParams as any, retrieveProductQueryConfig as any)],
  },
  {
    method: ["GET"],
    matcher: "/store/custom-admin/orders",
    middlewares: [validateAndTransformQuery(GetListParams as any, listOrdersQueryConfig as any)],
  },
  {
    method: ["GET"],
    matcher: "/store/custom-admin/orders/:id",
    middlewares: [validateAndTransformQuery(GetListParams as any, retrieveOrderQueryConfig as any)],
  },
];
