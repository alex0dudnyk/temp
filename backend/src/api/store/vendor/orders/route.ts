import type { MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";

export const GET = async (
  req: AuthenticatedMedusaRequestWithSalesChannelId ,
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
      // @ts-expect-error Medusa Remote Query accepts this filter at runtime
      sales_channel_id: salesChannelId,
    },
    pagination: {
      ...pagination,
      skip: pagination.skip!,
    },
  });

  return res.json({
    orders,
    count: metadata!.count,
    offset: metadata!.skip,
    limit: metadata!.take,
  });
};
