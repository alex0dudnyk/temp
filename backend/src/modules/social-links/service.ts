import { MedusaService } from "@medusajs/framework/utils";
import { SalesChannelSocialLinks } from "./models";

class SocialLinksModuleService extends MedusaService({
  SalesChannelSocialLinks,
}) {}

export default SocialLinksModuleService;
