import type { AuthenticatedMedusaRequest, MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys, Modules } from "@medusajs/framework/utils";

export const PUT = async (req: AuthenticatedMedusaRequest, res: MedusaResponse) => {
  const { customer_id } = req.params as any;
  const { sales_channel_id } = req.validatedBody as any;

  const link = req.scope.resolve(ContainerRegistrationKeys.LINK);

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

