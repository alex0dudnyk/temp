import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http";
import { PRICE_HISTORY_MODULE } from "../../../modules/price-history";
import PriceHistoryService from "../../../modules/price-history/service";

export const GET = async (
  req: MedusaRequest,
  res: MedusaResponse
) => {
  const variantIds = ([] as string[]).concat(
    (req.query["variant_id[]"] as any) ?? req.query.variant_id ?? []
  ).filter(Boolean);

  if (!variantIds.length) {
    return res.json({ price_history: {} });
  }

  const priceHistoryService = req.scope.resolve<PriceHistoryService>(
    PRICE_HISTORY_MODULE
  );

  const now = new Date();
  const thirtyDaysAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000);

  const records = await priceHistoryService.listVariantPriceHistories(
    { variant_id: variantIds as any, created_at: { $gte: thirtyDaysAgo } as any },
    { order: { created_at: "ASC" } as any }
  );

  const grouped = records.reduce((acc: Record<string, any[]>, rec: any) => {
    const key = rec.variant_id;
    if (!acc[key]) acc[key] = [];
    acc[key].push(rec);
    return acc;
  }, {});

  res.json({ price_history: grouped });
};
