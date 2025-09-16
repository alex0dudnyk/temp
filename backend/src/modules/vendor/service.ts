import { MedusaService } from "@medusajs/framework/utils";
import { VendorOOSProduct, VendorOOSVariant, VendorVisibilityCollection, VendorVisibilityProduct, VendorVisibilityVariant } from "./models";

class VendorModuleService extends MedusaService({
  VendorVisibilityProduct,
  VendorVisibilityCollection,
  VendorOOSProduct,
  VendorVisibilityVariant,
  VendorOOSVariant,
}) {}

export default VendorModuleService;








