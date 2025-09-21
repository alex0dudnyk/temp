import type { MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";


export const GET = async (
  req: AuthenticatedMedusaRequestWithSalesChannelId,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(
    ContainerRegistrationKeys.QUERY
  );

  const salesChannelId = req.salesChannelId;

  const { fields, pagination } = req.queryConfig;
// pagination is commented, cause query.index "counts" is not accurate
  const { data } = await query.index({
    entity: "product",
    fields: ["id"],
    filters: {
      ...req.filterableFields,
      sales_channels: {
        id: salesChannelId,
      },
    },
  });

  const productIds = data.map((p) => p.id).filter((p) => typeof p === "string") as string[];

  const { data: products, metadata } = await query.graph({
    entity: "product",
    fields,
    filters: {
      id: productIds,
    },
    pagination: {
      ...pagination,
      skip: pagination.skip!,
    },
  });

  return res.json({
    products,
    count: metadata!.count,
    offset: metadata!.skip,
    limit: metadata!.take,
  });
};
