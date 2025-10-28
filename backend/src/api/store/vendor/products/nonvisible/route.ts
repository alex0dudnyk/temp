import type { MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";
import VendorModuleService from "src/modules/vendor/service";
import { VENDOR_MODULE } from "../../../../../modules/vendor";

export const GET = async (
  req: AuthenticatedMedusaRequestWithSalesChannelId,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(
    ContainerRegistrationKeys.QUERY
  );

  const salesChannelId = req.salesChannelId;

  const { fields, pagination } = req.queryConfig;
  const filterIds = (req.filterableFields as any)?.product_id;
  const vendorService: VendorModuleService = req.scope.resolve(VENDOR_MODULE) as any;
  const [nonVisibleProducts, count] = await vendorService.listAndCountVendorVisibilityProducts(
    {
      sales_channel_id: salesChannelId,
      ...(filterIds ? { product_id: filterIds } : {}),
    },
  );

  return res.json({
    non_visible_product_ids: nonVisibleProducts.map((p) => p.product_id),
    count: count,
    offset: pagination.skip ?? 0,
    limit: pagination.take ?? 20
  });
};
