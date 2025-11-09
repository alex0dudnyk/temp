import { z } from "zod";

export const UpdateVendorSocialLinks = z
  .object({
    discord: z.string().nullable().optional(),
    telegram: z.string().nullable().optional(),
    tiktok: z.string().nullable().optional(),
    youtube: z.string().nullable().optional(),
    twitch: z.string().nullable().optional(),
    instagram: z.string().nullable().optional(),
  })
  .strict();
