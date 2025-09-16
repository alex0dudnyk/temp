export const productListFields = [
  "id",
  "title",
  "handle",
  "status",
  "created_at",
  "updated_at",
  "thumbnail",
  "collection_id",
  "type_id",
  "*variants",
  "*variants.prices",
  "*images",
  "*options",
  "*collection",
];

export const orderListFields = [
  "id",
  "display_id",
  "status",
  "created_at",
  "updated_at",
  "currency_code",
  "email",
  "subtotal",
  "tax_total",
  "shipping_total",
  "discount_total",
  "discount_tax_total",
  "total",
  "sales_channel_id",
  "payment_status",
  "fulfillment_status",
  "*items",
  "*items.variant",
  "*items.product",
  "*customer",
  "*shipping_address",
  "*billing_address",
];

export const variantListFields = [
  "id",
  "title",
  "sku",
  "created_at",
  "updated_at",
  "product_id",
  "*product",
  "*options",
];

export const listProductsQueryConfig = {
  defaults: productListFields,
  isList: true,
};

export const retrieveProductQueryConfig = {
  defaults: productListFields,
  isList: false,
};

export const listOrdersQueryConfig = {
  defaults: orderListFields,
  isList: true,
};

export const retrieveOrderQueryConfig = {
  defaults: orderListFields,
  isList: false,
};

export const listVariantsQueryConfig = {
  defaults: variantListFields,
  isList: true,
};

export const retrieveVariantQueryConfig = {
  defaults: variantListFields,
  isList: false,
};
