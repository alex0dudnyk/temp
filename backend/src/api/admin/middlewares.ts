import { validateAndTransformBody } from "@medusajs/framework";
import { MiddlewareRoute } from "@medusajs/medusa";
import { adminApprovalsMiddlewares } from "./approvals/middlewares";
import { adminCompaniesMiddlewares } from "./companies/middlewares";
import { adminQuotesMiddlewares } from "./quotes/middlewares";
import { AdminCreateVendorOwner, AdminUpdateVendorOwner } from "./vendor-owners/validators";

export const adminMiddlewares: MiddlewareRoute[] = [
  ...adminCompaniesMiddlewares,
  ...adminQuotesMiddlewares,
  ...adminApprovalsMiddlewares,
  /* Vendor Owners */
  {
    method: ["GET"],
    matcher: "/admin/vendor-owners",
    middlewares: [],
  },
  {
    method: ["POST"],
    matcher: "/admin/vendor-owners",
    middlewares: [validateAndTransformBody(AdminCreateVendorOwner)],
  },
  {
    method: ["PUT"],
    matcher: "/admin/vendor-owners/:customer_id",
    middlewares: [validateAndTransformBody(AdminUpdateVendorOwner)],
  },
  {
    method: ["DELETE"],
    matcher: "/admin/vendor-owners/:customer_id",
    middlewares: [],
  },
];
