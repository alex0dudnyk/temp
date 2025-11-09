import { createFindParams } from "@medusajs/medusa/api/utils/validators";
import { z } from "zod";

export type GetVendorOrdersParamsType = z.infer<typeof GetVendorOrdersParams>;
export const GetVendorOrdersParams = createFindParams({
  limit: 10,
  offset: 0,
});
