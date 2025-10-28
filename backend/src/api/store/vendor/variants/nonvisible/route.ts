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
  const filterIds = (req.filterableFields as any)?.variant_id;

  const vendorService: VendorModuleService = req.scope.resolve(VENDOR_MODULE) as any;
  const [nonVisibleVariants, count] = await vendorService.listAndCountVendorVisibilityVariants(
    {
      sales_channel_id: salesChannelId,
      ...(filterIds ? { variant_id: filterIds } : {}),
    },
    {
      take: pagination.take ?? 20,
      skip: pagination.skip ?? 0
    }
  );

  return res.json({
    non_visible_variant_ids: nonVisibleVariants.map((v) => v.variant_id),
    count: count,
    offset: pagination.skip ?? 0,
    limit: pagination.take ?? 20
  });
};
