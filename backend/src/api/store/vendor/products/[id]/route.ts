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

  const { id } = req.params as { id: string };

  const salesChannelId = req.salesChannelId;

  const { fields } = req.queryConfig;

  const { data: products } = await query.graph({
    entity: "products",
    fields,
    filters: {
      id
    },
    pagination: { skip: 0, take: 1 },
  });

  if (!products?.length) {
    return res.status(404).json({ message: "Product not found" });
  }

  return res.json({ product: products[0] });
};
