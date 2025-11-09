import { model } from "@medusajs/framework/utils";

export const SalesChannelSocialLinks = model.define("sales_channel_social_links", {
  id: model.id({ prefix: "scsl" }).primaryKey(),
  sales_channel_id: model.text().unique(),
  discord: model.text().nullable(),
  telegram: model.text().nullable(),
  tiktok: model.text().nullable(),
  youtube: model.text().nullable(),
  twitch: model.text().nullable(),
  instagram: model.text().nullable(),
});
