import type { MedusaResponse } from "@medusajs/framework";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";
import { AuthenticatedMedusaRequestWithSalesChannelId } from "@starter/types/vendor/req";
import { VENDOR_MODULE } from "../../../../../../modules/vendor";

export const POST = async (
  req: AuthenticatedMedusaRequestWithSalesChannelId,
  res: MedusaResponse
) => {
  const query = req.scope.resolve(
    ContainerRegistrationKeys.QUERY
  );

  const { id } = req.params as { id: string };
  const { value } = (req.body || {}) as { value?: boolean };
  if (typeof value !== "boolean") {
    return res.status(400).json({ message: "'value' must be boolean" });
  }

  const salesChannelId = req.salesChannelId;


  const vendorService = req.scope.resolve(VENDOR_MODULE) as any;

  if (value) {
    await vendorService.createVendorVisibilityProducts([
      { sales_channel_id: salesChannelId, product_id: id },
    ]);
  } else {
    await vendorService.deleteVendorVisibilityProducts({
      sales_channel_id: salesChannelId,
      product_id: id,
    });
  }

  return res.json({ id, nonvisible: value });
};
