import type { AuthenticatedMedusaRequest, MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys, Modules } from "@medusajs/framework/utils";

export const GET = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const sales_channel_id = (req as any)?.filterableFields?.sales_channel_id ?? (req as any)?.query?.sales_channel_id;

  const { data } = await query.graph({
    entity: "sales_channel_customer",
    fields: ["sales_channel_id", "customer_id", "customer.email"],
    filters: {
      ...(sales_channel_id ? { sales_channel_id } : {}),
    },
  });

  res.json({ vendor_owners: data });
};

export const POST = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  const { email, sales_channel_id } = req.validatedBody as any;

  const customerModule = req.scope.resolve(Modules.CUSTOMER);
  const link = req.scope.resolve(ContainerRegistrationKeys.LINK);
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);

  // Знайти існуючого кастомера за email
  const customers = await customerModule.listCustomers({ email });
  const customer = customers?.[0];
  if (!customer) {
    return res.status(404).json({ message: "Customer not found" });
  }

  // Заборонити більше ніж один sales_channel на кастомера
  const { data: existingCustomerLinks } = await query.graph({
    entity: "sales_channel_customer",
    fields: ["sales_channel_id"],
    filters: { customer_id: (customer as any).id },
  });
  if (existingCustomerLinks.length > 0) {
    return res.status(409).json({
      message: "Customer is already assigned to a sales channel",
      existing_sales_channel_id: existingCustomerLinks[0].sales_channel_id,
    });
  }

  const { data: existingSalesChannelLinks } = await query.graph({
    entity: "sales_channel_customer",
    fields: ["customer_id"],
    filters: { sales_channel_id },
  });
  if (existingSalesChannelLinks.length > 0) {
    return res.status(409).json({
      message: "Sales channel already has a vendor assigned",
      existing_customer_id: existingSalesChannelLinks[0].customer_id,
    });
  }

  // Залінкувати з сейлзченелом
  await link.create({
    [Modules.SALES_CHANNEL]: { sales_channel_id },
    [Modules.CUSTOMER]: { customer_id: (customer as any).id },
  });

  res.json({ customer_id: (customer as any).id, sales_channel_id });
};

export const PUT = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  const { customer_id } = req.params as any;
  const { sales_channel_id } = req.validatedBody as any;

  const link = req.scope.resolve(ContainerRegistrationKeys.LINK);

  // Додаємо ще один зв'язок (мульти-вендори на канал підтримуються isList: true)
  await link.create({
    [Modules.SALES_CHANNEL]: { sales_channel_id },
    [Modules.CUSTOMER]: { customer_id },
  });

  res.json({ customer_id, sales_channel_id });
};

export const DELETE = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  const { customer_id } = req.params as any;
  const { sales_channel_id } = (req.query || {}) as any;

  const link = req.scope.resolve(ContainerRegistrationKeys.LINK);

  await link.dismiss({
    [Modules.SALES_CHANNEL]: { sales_channel_id },
    [Modules.CUSTOMER]: { customer_id },
  });

  res.json({ success: true });
};
