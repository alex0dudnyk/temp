import { MedusaService } from "@medusajs/framework/utils";
import { VariantPriceHistory } from "./models";

class PriceHistoryService extends MedusaService({
  VariantPriceHistory,
}) {}

export default PriceHistoryService;
