export const orderFields = [
  "id",
  "status",
  "display_id",
  "currency_code",
  "total",
  "created_at",
  "updated_at",
  "*customer",
  "*payment_collections",
  "*fulfillments",
  "*items",
  "*summary",
];

export const listOrdersTransformQueryConfig = {
  defaults: orderFields,
  isList: true,
};

export const retrieveOrderTransformQueryConfig = {
  defaults: orderFields,
  isList: false,
};

