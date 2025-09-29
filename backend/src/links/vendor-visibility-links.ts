import { defineLink } from "@medusajs/framework/utils";
import SalesChannelModule from "@medusajs/medusa/sales-channel";
import VendorModule from "../modules/vendor";

export default [
  defineLink(SalesChannelModule.linkable.salesChannel, {
    linkable: VendorModule.linkable.vendorVisibilityProduct,
    isList: true,
  }),
  defineLink(SalesChannelModule.linkable.salesChannel, {
    linkable: VendorModule.linkable.vendorVisibilityCollection,
    isList: true,
  }),
  defineLink(SalesChannelModule.linkable.salesChannel, {
    linkable: VendorModule.linkable.vendorVisibilityVariant,
    isList: true,
  }),
  defineLink(SalesChannelModule.linkable.salesChannel, {
    linkable: VendorModule.linkable.vendorOosProduct,
    isList: true,
  }),
  defineLink(SalesChannelModule.linkable.salesChannel, {
    linkable: VendorModule.linkable.vendorOosVariant,
    isList: true,
  }),
];
