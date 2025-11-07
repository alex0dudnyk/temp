import type { MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";
import { GetVendorOrdersParamsType } from "./validators";

export const GET = async (
  req: AuthenticatedMedusaRequestWithSalesChannelId<GetVendorOrdersParamsType>,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(
    ContainerRegistrationKeys.QUERY
  );

  const salesChannelId = req.salesChannelId;

  const { fields, pagination } = req.queryConfig;

  const { data: orders, metadata } = await query.graph({
    entity: "order",
    fields,
    filters: {
      ...req.filterableFields,
      // @ts-ignore - sales_channel_id is a valid filter at runtime
      sales_channel_id: salesChannelId,
    },
    pagination: {
      ...pagination,
      skip: pagination.skip!,
      order: { created_at: "DESC" },
    },
  });

  return res.json({
    orders,
    count: metadata!.count,
    offset: metadata!.skip,
    limit: metadata!.take,
  });
};
