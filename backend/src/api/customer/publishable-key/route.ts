import type { AuthenticatedMedusaRequest, MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys, Modules } from "@medusajs/framework/utils";

export const GET = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  // Переконаймося, що є залогінений кастомер
  const customerId = req.auth_context?.actor_id;
  if (!customerId) {
    return res.status(401).json({ message: "Unauthorized" });
  }

  // 1) Знаходимо єдиний sales_channel_id для кастомера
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

  // 2) Знаходимо publishable API key, прив'язаний до цього sales channel
  const apiKeyModule = req.scope.resolve(Modules.API_KEY);
  // listApiKeys не фільтрує за каналом напряму, отже використаємо query.graph для посилань
  const { data: keyLinks } = await query.graph({
    entity: "api_key_sales_channel",
    fields: ["api_key_id"],
    filters: { sales_channel_id: salesChannelId },
  });

  if (!keyLinks?.length) {
    return res.status(404).json({ message: "No publishable key linked to this sales channel" });
  }

  // Виберемо перший ключ
  const apiKeyId = keyLinks[0].api_key_id as string;
  const key = await apiKeyModule.retrieveApiKey(apiKeyId);

  if (!key || key.type !== "publishable") {
    return res.status(404).json({ message: "Publishable key not found" });
  }

  // 3) Повертаємо ключ і пов'язаний канал
  return res.json({
    publishable_key: key.id,
    sales_channel_id: salesChannelId,
  });
};
