import { model } from "@medusajs/framework/utils";

export const VendorOOSVariant = model.define("vendor_oos_variant", {
  id: model.id({ prefix: "vov" }).primaryKey(),
  sales_channel_id: model.text(),
  variant_id: model.text(),
}).indexes([
  {
    on: ["variant_id", "sales_channel_id"],
    unique: true,
  },
]);
