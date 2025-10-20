import { SubscriberArgs, type SubscriberConfig } from "@medusajs/framework";
import { AdminPrice } from "@medusajs/framework/types";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";
import { PRICE_HISTORY_MODULE } from "../modules/price-history";
import PriceHistoryService from "../modules/price-history/service";

type VariantWithPrices = {
  id: string;
  prices: (AdminPrice & { rules_count: number })[];
}

export default async function priceUpdate({
  event: { data },
  container,
}: SubscriberArgs<{ id: string }>) {
  const logger = container.resolve("logger")

  logger.info(`Price updated for product variant, ${JSON.stringify(data, null, "\t")}`)

  const variantId = data.id;

  const query = container.resolve(ContainerRegistrationKeys.QUERY)

  const { data: variantidWithPrices } = await query.graph({
    entity: "variant",
    fields: [
      "prices.*",
    ],
    filters: {
      id: variantId,
    },
  }) as unknown as { data: VariantWithPrices[] };

  const variant = variantidWithPrices[0];

  const basePrice = getBasePriceOfPriceList(variant?.prices);

  if (!basePrice) {
    logger.info(`No base price found for product variant, ${variantId}`)
    return;
  }

  logger.info(`Base price found for product variant, ${variantId}, ${basePrice}`)

  const priceHistoryService = container.resolve<PriceHistoryService>(PRICE_HISTORY_MODULE)

  await priceHistoryService.createVariantPriceHistories([
    {
      variant_id: variantId,
      amount: basePrice,
    },
  ])
}

export const config: SubscriberConfig = { event: "product-variant.updated" }

function getBasePriceOfPriceList(priceList: VariantWithPrices["prices"]) {
  const basePrice = priceList.find((price: VariantWithPrices["prices"][0]) => price.rules_count === 0);
  return basePrice?.amount || null;
}
