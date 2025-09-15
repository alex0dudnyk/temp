import { createSelectParams } from "@medusajs/medusa/api/utils/validators";
import { z } from "zod";

export const StoreGetVisibilityParams = createSelectParams();

export const StoreToggleVisibilityBody = z
  .object({
    ids: z.array(z.string()),
  })
  .strict();

export const StoreGetOOSParams = createSelectParams();

export const StoreToggleOOSBody = z
  .object({
    // Використовується як для product_ids, так і для variant_ids
    ids: z.array(z.string()),
  })
  .strict();
