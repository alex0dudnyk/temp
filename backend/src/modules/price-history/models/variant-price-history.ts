import { model } from "@medusajs/framework/utils";

// Фіксує історію зміни ціни для варіанта: variant_id : created_at : amount (minor units)
export const VariantPriceHistory = model.define("variant_price_history", {
  id: model
    .id({
      prefix: "vph",
    })
    .primaryKey(),
  variant_id: model.text(),
  amount: model.bigNumber(),
}).indexes([
  {
    on: ["variant_id"],
  },
]);
