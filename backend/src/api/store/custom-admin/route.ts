import type { AuthenticatedMedusaRequest, MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys, Modules } from "@medusajs/framework/utils";

const getSingleChannelId = async (req: AuthenticatedMedusaRequest): Promise<string> => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const { data } = await query.graph({
    entity: "sales_channel_customer",
    fields: ["sales_channel_id"],
    filters: { customer_id: req.auth_context?.actor_id },
  });
  if (!data.length) {
    throw Object.assign(new Error("Customer is not assigned to any sales channel"), { status: 403 });
  }
  if (data.length > 1) {
    throw Object.assign(new Error("Customer is assigned to multiple sales channels"), { status: 409 });
  }
  return data[0].sales_channel_id as string;
};

export const GET_products = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const productModule = req.scope.resolve(Modules.PRODUCT);
  const salesChannelId = await getSingleChannelId(req);

  const { fields, pagination } = (req as any).queryConfig || { fields: undefined, pagination: {} };

  const [products, count] = await productModule.listAndCountProducts(
    {
      sales_channel_id: salesChannelId,
    } as any,
    {
      select: fields,
      skip: pagination?.skip,
      take: pagination?.take,
    } as any
  );

  res.json({
    products,
    count,
    offset: pagination?.skip ?? 0,
    limit: pagination?.take ?? products.length,
  });
};

export const GET_products_id = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const productModule = req.scope.resolve(Modules.PRODUCT);
  const salesChannelId = await getSingleChannelId(req);

  const { id } = (req as any).params;
  const { fields } = (req as any).queryConfig || { fields: undefined };

  const product = await productModule.retrieveProduct(id, { select: fields } as any);

  // Проста перевірка доступності продукту в каналі
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const { data: scProducts } = await query.graph({
    entity: "product",
    fields: ["id", "*sales_channels"],
    filters: { id },
  });
  const isInChannel = (scProducts?.[0]?.sales_channels || []).some((sc: any) => sc.id === salesChannelId);
  if (!isInChannel) {
    return res.status(403).json({ message: "Product not available in your sales channel" });
  }

  res.json({ product });
};

export const GET_orders = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const salesChannelId = await getSingleChannelId(req);
  const { fields, pagination } = (req as any).queryConfig || { fields: undefined, pagination: {} };

  const { data: orders, metadata } = await query.graph({
    entity: "order",
    fields: fields || [
      "id",
      "display_id",
      "status",
      "created_at",
      "sales_channel_id",
      "*items",
      "*items.variant",
      "*items.product",
      "*customer",
    ],
    filters: { sales_channel_id: salesChannelId },
    pagination: { skip: pagination?.skip, take: pagination?.take },
  });

  res.json({
    orders,
    count: metadata?.count ?? orders.length,
    offset: metadata?.skip ?? 0,
    limit: metadata?.take ?? orders.length,
  });
};

export const GET_orders_id = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const salesChannelId = await getSingleChannelId(req);
  const { id } = (req as any).params;
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const { fields } = (req as any).queryConfig || { fields: undefined };

  const { data: orders } = await query.graph({
    entity: "order",
    fields: fields || [
      "id",
      "display_id",
      "status",
      "created_at",
      "sales_channel_id",
      "*items",
      "*items.variant",
      "*items.product",
      "*customer",
    ],
    filters: { id },
  });

  const order = orders?.[0];
  if (!order) {
    return res.status(404).json({ message: "Order not found" });
  }
  if (order.sales_channel_id !== salesChannelId) {
    return res.status(403).json({ message: "Order not available in your sales channel" });
  }

  res.json({ order });
};

export const GET_variants = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const productModule = req.scope.resolve(Modules.PRODUCT);
  const salesChannelId = await getSingleChannelId(req);
  const { fields, pagination } = (req as any).queryConfig || { fields: undefined, pagination: {} };

  // Отримати варіанти лише продуктів із каналу: спочатку знайдемо продукти каналу
  const [products] = await productModule.listAndCountProducts(
    { sales_channel_id: salesChannelId } as any,
    { select: ["id"], take: 10000 } as any
  );
  const productIds = products.map((p: any) => p.id);

  const [variants, count] = await productModule.listAndCountProductVariants(
    { product_id: productIds } as any,
    { select: fields, skip: pagination?.skip, take: pagination?.take } as any
  );

  res.json({
    variants,
    count,
    offset: pagination?.skip ?? 0,
    limit: pagination?.take ?? variants.length,
  });
};

export const GET_variants_id = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const productModule = req.scope.resolve(Modules.PRODUCT);
  const salesChannelId = await getSingleChannelId(req);
  const { id } = (req as any).params;
  const { fields } = (req as any).queryConfig || { fields: undefined };

  const variant = await productModule.retrieveProductVariant(id, { select: fields } as any);

  // Перевірити, що варіант належить продукту доступному в каналі
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const { data } = await query.graph({
    entity: "product",
    fields: ["id", "*variants", "*sales_channels"],
    filters: { id: (variant as any).product_id },
  });
  const product = data?.[0];
  const isInChannel = (product?.sales_channels || []).some((sc: any) => sc.id === salesChannelId);
  if (!isInChannel) {
    return res.status(403).json({ message: "Variant not available in your sales channel" });
  }

  res.json({ variant });
};
