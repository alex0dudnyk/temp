import type { MedusaRequest, MedusaResponse } from "@medusajs/framework";
import { SOCIAL_LINKS_MODULE } from "../../../../modules/social-links";

export const GET = async (req: MedusaRequest, res: MedusaResponse) => {
  const { sales_channel_id } = req.params;
  const socialLinksService = req.scope.resolve(SOCIAL_LINKS_MODULE);

  const socialLinks = await socialLinksService.listSalesChannelSocialLinks({
    sales_channel_id,
  });

  if (!socialLinks.length) {
    return res.json({
      social_links: {
        sales_channel_id,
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
