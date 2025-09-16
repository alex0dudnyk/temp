import { model } from "@medusajs/framework/utils";

export const VendorVisibilityProduct = model.define("vendor_visibility_product", {
  id: model.id({ prefix: "vvp" }).primaryKey(),
  sales_channel_id: model.text(),
  product_id: model.text(),
});








