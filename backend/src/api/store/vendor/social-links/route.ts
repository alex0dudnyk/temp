import type { MedusaResponse } from "@medusajs/framework";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";
import { SOCIAL_LINKS_MODULE } from "../../../../modules/social-links";
import SocialLinksModuleService from "../../../../modules/social-links/service";

export const GET = async (
  req: AuthenticatedMedusaRequestWithSalesChannelId,
  res: MedusaResponse
) => {
  const salesChannelId = req.salesChannelId;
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

export const PUT = async (
  req: AuthenticatedMedusaRequestWithSalesChannelId,
  res: MedusaResponse
) => {
  const salesChannelId = req.salesChannelId;
  const { discord, telegram, tiktok, youtube, twitch, instagram } = req.validatedBody as any;
  const socialLinksService = req.scope.resolve(SOCIAL_LINKS_MODULE) as SocialLinksModuleService;

  const existingSocialLinks = await socialLinksService.listSalesChannelSocialLinks({
    sales_channel_id: salesChannelId,
  });

  let socialLinks;

  if (existingSocialLinks.length > 0) {
    [socialLinks] = await socialLinksService.updateSalesChannelSocialLinks([
      {
        id: existingSocialLinks[0].id,
        discord,
        telegram,
        tiktok,
        youtube,
        twitch,
        instagram,
      },
    ]);
  } else {
    [socialLinks] = await socialLinksService.createSalesChannelSocialLinks([
      {
        sales_channel_id: salesChannelId,
        discord,
        telegram,
        tiktok,
        youtube,
        twitch,
        instagram,
      },
    ]);
  }

  res.json({ social_links: socialLinks });
};
