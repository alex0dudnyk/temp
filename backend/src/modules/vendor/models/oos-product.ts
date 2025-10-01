import { model } from "@medusajs/framework/utils";

export const VendorOOSProduct = model.define("vendor_oos_product", {
  id: model.id({ prefix: "vop" }).primaryKey(),
  sales_channel_id: model.text(),
  product_id: model.text(),
}).indexes([
  {
    on: ["product_id", "sales_channel_id"],
    unique: true,
  },
]);
