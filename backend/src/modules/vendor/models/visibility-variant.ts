import { model } from "@medusajs/framework/utils";

export const VendorVisibilityVariant = model.define("vendor_visibility_variant", {
  id: model.id({ prefix: "vvv" }).primaryKey(),
  sales_channel_id: model.text(),
  variant_id: model.text(),
}).indexes([
  {
    on: ["variant_id", "sales_channel_id"],
    unique: true,
  },
]);
