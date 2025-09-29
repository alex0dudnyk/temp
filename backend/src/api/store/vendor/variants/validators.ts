import {
    createFindParams,
    createOperatorMap,
} from "@medusajs/medusa/api/utils/validators";
import { z } from "zod";

export const VendorVariantListParams = createFindParams()
  .merge(
    z.object({
      variant_id: z.union([z.string(), z.array(z.string()), createOperatorMap()]).optional(),
    })
  )
  .strict();

export const VendorProductListParams = createFindParams()
  .merge(
    z.object({
      product_id: z.union([z.string(), z.array(z.string()), createOperatorMap()]).optional(),
    })
  )
  .strict();

