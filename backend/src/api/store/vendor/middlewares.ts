import { validateAndTransformBody, validateAndTransformQuery } from "@medusajs/framework";
import { MiddlewareRoute, authenticate } from "@medusajs/medusa";
import { StoreGetOOSParams, StoreGetVisibilityParams, StoreToggleOOSBody, StoreToggleVisibilityBody } from "./validators";

export const storeVendorMiddlewares: MiddlewareRoute[] = [
  {
    method: ["ALL"],
    matcher: "/store/vendor*",
    middlewares: [authenticate("customer", ["session", "bearer"])],
  },
  /* Visibility: variants */
  {
    method: ["GET"],
    matcher: "/store/vendor/visibility/variants",
    middlewares: [validateAndTransformQuery(StoreGetVisibilityParams as any, { defaults: {} } as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/visibility/variants/hide",
    middlewares: [validateAndTransformBody(StoreToggleVisibilityBody as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/visibility/variants/show",
    middlewares: [validateAndTransformBody(StoreToggleVisibilityBody as any)],
  },
  {
    method: ["GET"],
    matcher: "/store/vendor/me",
    middlewares: [],
  },
    /* Visibility: products */
  {
    method: ["GET"],
    matcher: "/store/vendor/visibility/products",
    middlewares: [validateAndTransformQuery(StoreGetVisibilityParams as any, { defaults: {} } as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/visibility/products/hide",
    middlewares: [validateAndTransformBody(StoreToggleVisibilityBody as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/visibility/products/show",
    middlewares: [validateAndTransformBody(StoreToggleVisibilityBody as any)],
  },
    /* Visibility: collections */
  {
    method: ["GET"],
    matcher: "/store/vendor/visibility/collections",
    middlewares: [validateAndTransformQuery(StoreGetVisibilityParams as any, { defaults: {} } as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/visibility/collections/hide",
    middlewares: [validateAndTransformBody(StoreToggleVisibilityBody as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/visibility/collections/show",
    middlewares: [validateAndTransformBody(StoreToggleVisibilityBody as any)],
  },
    /* OOS: products */
  {
    method: ["GET"],
    matcher: "/store/vendor/stock/products",
    middlewares: [validateAndTransformQuery(StoreGetOOSParams as any, { defaults: {} } as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/stock/products/mark-oos",
    middlewares: [validateAndTransformBody(StoreToggleOOSBody as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/stock/products/mark-in-stock",
    middlewares: [validateAndTransformBody(StoreToggleOOSBody as any)],
  },
  /* OOS: variants */
  {
    method: ["GET"],
    matcher: "/store/vendor/stock/variants",
    middlewares: [validateAndTransformQuery(StoreGetOOSParams as any, { defaults: {} } as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/stock/variants/mark-oos",
    middlewares: [validateAndTransformBody(StoreToggleOOSBody as any)],
  },
  {
    method: ["POST"],
    matcher: "/store/vendor/stock/variants/mark-in-stock",
    middlewares: [validateAndTransformBody(StoreToggleOOSBody as any)],
  },
];
