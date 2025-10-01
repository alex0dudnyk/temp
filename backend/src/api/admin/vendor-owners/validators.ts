import { z } from "zod";

export const AdminCreateVendorOwner = z
  .object({
    email: z.string().email(),
    sales_channel_id: z.string(),
  })
  .strict();

export const AdminUpdateVendorOwner = z
  .object({
    sales_channel_id: z.string(),
  })
  .strict();
