import type { MedusaRequest, MedusaResponse } from "@medusajs/framework";
import { SOCIAL_LINKS_MODULE } from "../../../modules/social-links";
import SocialLinksModuleService from "../../../modules/social-links/service";

export const GET = async (req: MedusaRequest, res: MedusaResponse) => {
  const salesChannelId = (req as any)?.publishable_key_context?.sales_channel_ids?.[0];

  if (!salesChannelId) {
    return res.status(400).json({
      message: "No sales channel found in publishable key context"
    });
  }

  const socialLinksService = req.scope.resolve(SOCIAL_LINKS_MODULE) as SocialLinksModuleService;

  const socialLinks = await socialLinksService.listSalesChannelSocialLinks({
    sales_channel_id: salesChannelId,
  });

  if (!socialLinks.length) {
    return res.json({
      social_links: {
        sales_channel_id: salesChannelId,
        discord: null,
        telegram: null,
        tiktok: null,
        youtube: null,
        twitch: null,
        instagram: null,
      },
    });
  }

  res.json({ social_links: socialLinks[0] });
};
