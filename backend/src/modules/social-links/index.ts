import { Module } from "@medusajs/framework/utils";
import SocialLinksModuleService from "./service";

export const SOCIAL_LINKS_MODULE = "socialLinks";

export default Module(SOCIAL_LINKS_MODULE, {
  service: SocialLinksModuleService,
});
