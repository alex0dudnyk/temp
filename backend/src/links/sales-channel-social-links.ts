import { defineLink } from "@medusajs/framework/utils";
import SalesChannelModule from "@medusajs/medusa/sales-channel";
import SocialLinksModule from "../modules/social-links";

export default defineLink(
  {
    linkable: SalesChannelModule.linkable.salesChannel,
    field: "id",
  },
  {
    linkable: SocialLinksModule.linkable.salesChannelSocialLinks,
    field: "sales_channel_id",
  },
  {
    readOnly: true,
  }
);
