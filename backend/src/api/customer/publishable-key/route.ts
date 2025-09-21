import type { AuthenticatedMedusaRequest, MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";

export const GET = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  const customerId = req.auth_context?.actor_id;
  if (!customerId) {
    return res.status(401).json({ message: "Unauthorized" });
  }

  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const { data } = await query.graph({
    entity: "sales_channel_customer",
    fields: ["sales_channel_id"],
    filters: { customer_id: customerId },
  });

  if (!data?.length) {
    return res.status(403).json({ message: "Customer is not linked to a sales channel" });
  }
  if (data.length > 1) {
    return res.status(409).json({ message: "Customer linked to multiple sales channels" });
  }
  const salesChannelId: string = data[0].sales_channel_id;

  const { data: scWithKeys } = await query.graph({
    entity: "sales_channel",
    fields: ["publishable_api_keys.*"],
    filters: { id: salesChannelId },
  });

  const publishableKeys = (scWithKeys?.[0]?.publishable_api_keys || []) as Array<{ id: string; created_at?: string; updated_at?: string; token: string }>;
  if (!publishableKeys.length) {
    return res.status(404).json({ message: "No publishable key linked to this sales channel" });
  }

  publishableKeys.sort((a, b) => {
    const aTime = a.created_at ? new Date(a.created_at).getTime() : 0;
    const bTime = b.created_at ? new Date(b.created_at).getTime() : 0;
    return bTime - aTime;
  });
  const key = publishableKeys[0].token;

  return res.json({
    publishable_key: key,
    sales_channel_id: salesChannelId,
  });
};
