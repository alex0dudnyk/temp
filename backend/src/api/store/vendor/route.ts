import type { AuthenticatedMedusaRequest, MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys, Modules } from "@medusajs/framework/utils";

const getSingleChannelId = async (req: AuthenticatedMedusaRequest): Promise<string> => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const { data } = await query.graph({
    entity: "sales_channel_customer",
    fields: ["sales_channel_id"],
    filters: {
      customer_id: req.auth_context?.actor_id,
    },
  });
  if (!data.length) {
    throw Object.assign(new Error("Customer is not assigned to any sales channel"), { status: 403 });
  }
  if (data.length > 1) {
    throw Object.assign(new Error("Customer is assigned to multiple sales channels"), { status: 409 });
  }
  return data[0].sales_channel_id as string;
};

export const GET = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  // /store/vendor/me
  const id = await getSingleChannelId(req);
  res.json({ sales_channel_ids: [id] });
};

export const GET_visibility_products = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const salesChannelId = await getSingleChannelId(req);

  const { data } = await query.graph({
    entity: "vendor_visibility_product",
    fields: ["product_id"],
    filters: { sales_channel_id: salesChannelId },
  });
  res.json({ hidden_product_ids: data.map((r: any) => r.product_id) });
};

export const POST_visibility_products_hide = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  // Прив'язуємо кожен товар до "vendor_visibility_product" (кастомна модель) — потребує вашого модуля
  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.create({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        // ПРИМІТКА: місце для вашого модуля видимості
        vendor_visibility_product: { product_ids: ids },
      } as any)
    )
  );

  res.json({ hidden_product_ids: ids });
};

export const POST_visibility_products_show = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.dismiss({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_visibility_product: { product_ids: ids },
      } as any)
    )
  );

  res.json({ hidden_product_ids: [] });
};

// Колекції — аналогічно (плейсхолдери під ваш модуль)
export const GET_visibility_collections = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const salesChannelId = await getSingleChannelId(req);

  const { data } = await query.graph({
    entity: "vendor_visibility_collection",
    fields: ["collection_id"],
    filters: { sales_channel_id: salesChannelId },
  });
  res.json({ hidden_collection_ids: data.map((r: any) => r.collection_id) });
};

export const POST_visibility_collections_hide = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.create({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_visibility_collection: { collection_ids: ids },
      } as any)
    )
  );

  res.json({ hidden_collection_ids: ids });
};

export const POST_visibility_collections_show = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.dismiss({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_visibility_collection: { collection_ids: ids },
      } as any)
    )
  );

  res.json({ hidden_collection_ids: [] });
};

// OOS для продуктів — плейсхолдери під ваш модуль
export const GET_stock_products = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const salesChannelId = await getSingleChannelId(req);

  const { data } = await query.graph({
    entity: "vendor_oos_product",
    fields: ["product_id"],
    filters: { sales_channel_id: salesChannelId },
  });
  res.json({ oos_product_ids: data.map((r: any) => r.product_id) });
};

export const POST_stock_products_mark_oos = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.create({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_oos_product: { product_ids: ids },
      } as any)
    )
  );

  res.json({ oos_product_ids: ids });
};

export const POST_stock_products_mark_in_stock = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.dismiss({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_oos_product: { product_ids: ids },
      } as any)
    )
  );

  res.json({ oos_product_ids: [] });
};

export const GET_visibility_variants = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const salesChannelId = await getSingleChannelId(req);

  const { data } = await query.graph({
    entity: "vendor_visibility_variant",
    fields: ["variant_id"],
    filters: { sales_channel_id: salesChannelId },
  });
  res.json({ hidden_variant_ids: data.map((r: any) => r.variant_id) });
};

export const POST_visibility_variants_hide = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.create({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_visibility_variant: { variant_ids: ids },
      } as any)
    )
  );

  res.json({ hidden_variant_ids: ids });
};

export const POST_visibility_variants_show = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.dismiss({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_visibility_variant: { variant_ids: ids },
      } as any)
    )
  );

  res.json({ hidden_variant_ids: [] });
};

export const GET_stock_variants = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(ContainerRegistrationKeys.QUERY);
  const salesChannelId = await getSingleChannelId(req);

  const { data } = await query.graph({
    entity: "vendor_oos_variant",
    fields: ["variant_id"],
    filters: { sales_channel_id: salesChannelId },
  });
  res.json({ oos_variant_ids: data.map((r: any) => r.variant_id) });
};

export const POST_stock_variants_mark_oos = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.create({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_oos_variant: { variant_ids: ids },
      } as any)
    )
  );

  res.json({ oos_variant_ids: ids });
};

export const POST_stock_variants_mark_in_stock = async (
  req: AuthenticatedMedusaRequest,
  res: MedusaResponse
) => {
  const remoteLink = req.scope.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  const salesChannelId = await getSingleChannelId(req);
  const { ids } = req.validatedBody as any;

  await Promise.all(
    [salesChannelId].map((scId) =>
      remoteLink.dismiss({
        [Modules.SALES_CHANNEL]: { sales_channel_id: scId },
        vendor_oos_variant: { variant_ids: ids },
      } as any)
    )
  );

  res.json({ oos_variant_ids: [] });
};
