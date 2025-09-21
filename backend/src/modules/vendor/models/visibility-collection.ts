import { model } from "@medusajs/framework/utils";

export const VendorVisibilityCollection = model.define("vendor_visibility_collection", {
  id: model.id({ prefix: "vvc" }).primaryKey(),
  sales_channel_id: model.text(),
  collection_id: model.text(),
}).indexes([
  {
    on: ["collection_id", "sales_channel_id"],
    unique: true,
  },
]);
