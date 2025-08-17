

import { MedusaContainer } from "@medusajs/medusa";
import { logger } from "@medusajs/utils";

export default async function seedV1(container: MedusaContainer): Promise<void> {
  // Services
  const regionService = container.resolve<RegionService>("regionService");
  const productService = container.resolve<ProductService>("productService");
  const productVariantService = container.resolve<ProductVariantService>("productVariantService");
  const storeService = container.resolve<StoreService>("storeService");
  const salesChannelService = container.resolve<SalesChannelService>("salesChannelService");
  const shippingProfileService = container.resolve<ShippingProfileService>("shippingProfileService");
  const shippingOptionService = container.resolve<ShippingOptionService>("shippingOptionService");
  const stockLocationService = container.resolve<StockLocationService>("stockLocationService");
  const publishableApiKeyService = container.resolve<PublishableApiKeyService>("publishableApiKeyService");

  // 1. Regions
  const regionData = [
    {
      name: "Arabic",
      currency_code: "usdt",
      tax_rate: 0,
      payment_providers: ["pp_usdt"],
      fulfillment_providers: [],
      countries: [
        { iso_2: "ae", name: "United Arab Emirates" },
        { iso_2: "sa", name: "Saudi Arabia" },
      ],
    },
    {
      name: "USA",
      currency_code: "usdt",
      tax_rate: 0,
      payment_providers: ["pp_usdt"],
      fulfillment_providers: [],
      countries: [
        { iso_2: "us", name: "United States" },
      ],
    },
    {
      name: "Europe",
      currency_code: "usdt",
      tax_rate: 0,
      payment_providers: ["pp_usdt"],
      fulfillment_providers: [],
      countries: [
        { iso_2: "de", name: "Germany" },
        { iso_2: "fr", name: "France" },
        { iso_2: "uk", name: "United Kingdom" },
      ],
    },
  ];

  // Remove all regions first (if required)
  // await regionService.deleteAll();
  const regions = [];
  for (const r of regionData) {
    let region = await regionService.retrieveByName(r.name).catch(() => null);
    if (!region) {
      region = await regionService.create({
        name: r.name,
        currency_code: r.currency_code,
        tax_rate: r.tax_rate,
        payment_providers: r.payment_providers,
        fulfillment_providers: r.fulfillment_providers,
        countries: r.countries.map(c => c.iso_2),
      });
    }
    regions.push(region);
  }

  // 2. Sales Channels (storefronts)
  const salesChannels = [];
  for (const name of ["WAW2 Storefront", "FAFA Storefront"]) {
    let sc = await salesChannelService.retrieveByName(name).catch(() => null);
    if (!sc) {
      sc = await salesChannelService.create({
        name,
        is_disabled: false,
      });
    }
    salesChannels.push(sc);
  }
  const [waw2Channel, fafaChannel] = salesChannels;

  // 3. Store config
  const store = await storeService.retrieve();
  await storeService.update(store.id, {
    default_sales_channel_id: waw2Channel.id,
    supported_currency_codes: ["usdt"],
    supported_languages: ["en", "ar", "uk"],
  });

  // 4. Shipping Profiles/Options per region
  let defaultProfile = await shippingProfileService.retrieveDefault();
  for (const region of regions) {
    // Standard
    await shippingOptionService.create({
      name: "Standard Shipping",
      region_id: region.id,
      profile_id: defaultProfile.id,
      provider_id: "manual",
      price_type: "flat_rate",
      amount: 300, // 3 USDT
      is_return: false,
      data: {},
      requirements: [],
      admin_only: false,
      metadata: { type: "standard" },
      currency_code: "usdt",
    }).catch(() => {});
    // Express
    await shippingOptionService.create({
      name: "Express Shipping",
      region_id: region.id,
      profile_id: defaultProfile.id,
      provider_id: "manual",
      price_type: "flat_rate",
      amount: 600, // 6 USDT
      is_return: false,
      data: {},
      requirements: [],
      admin_only: false,
      metadata: { type: "express" },
      currency_code: "usdt",
    }).catch(() => {});
  }

  // 5. Stock Location
  let stockLocation = await stockLocationService.retrieveByName("Primary Warehouse").catch(() => null);
  if (!stockLocation) {
    stockLocation = await stockLocationService.create({
      name: "Primary Warehouse",
      address: {
        address_1: "Frankfurt Warehouse",
        country_code: "de",
        city: "Frankfurt",
        postal_code: "60311",
      },
    });
  }

  // 6. Products (two games only, each with variants, each restricted to their sales channel)
  // Remove demo products if any
  // await productService.deleteAll();

  // WAW2 Gold
  let waw2Product = await productService.retrieveByHandle("waw2-gold").catch(() => null);
  if (!waw2Product) {
    waw2Product = await productService.create({
      title: "WAW2 Gold",
      handle: "waw2-gold",
      description: "Gold for WAW2 Game",
      type: { value: "game-currency" },
      sales_channels: [waw2Channel.id],
      status: "published",
      options: [{ title: "Amount" }],
      variants: [
        {
          title: "1000 Gold",
          sku: "WAW2-1000",
          options: [{ value: "1000" }],
          prices: [{ currency_code: "usdt", amount: 1000 }],
          inventory_quantity: 1000,
        },
        {
          title: "5000 Gold",
          sku: "WAW2-5000",
          options: [{ value: "5000" }],
          prices: [{ currency_code: "usdt", amount: 4500 }],
          inventory_quantity: 1000,
        },
      ],
    });
  }
  // FAFA Gold
  let fafaProduct = await productService.retrieveByHandle("fafa-gold").catch(() => null);
  if (!fafaProduct) {
    fafaProduct = await productService.create({
      title: "FAFA Gold",
      handle: "fafa-gold",
      description: "Gold for FAFA Game",
      type: { value: "game-currency" },
      sales_channels: [fafaChannel.id],
      status: "published",
      options: [{ title: "Amount" }],
      variants: [
        {
          title: "1000 Gold",
          sku: "FAFA-1000",
          options: [{ value: "1000" }],
          prices: [{ currency_code: "usdt", amount: 1200 }],
          inventory_quantity: 1000,
        },
        {
          title: "5000 Gold",
          sku: "FAFA-5000",
          options: [{ value: "5000" }],
          prices: [{ currency_code: "usdt", amount: 5000 }],
          inventory_quantity: 1000,
        },
      ],
    });
  }

  // 7. Publishable API keys per storefront
  for (const [channel, keyName] of [
    [waw2Channel, "waw2-storefront-key"],
    [fafaChannel, "fafa-storefront-key"],
  ] as const) {
    let key = await publishableApiKeyService.list({ title: keyName }).then(list => list[0]).catch(() => null);
    if (!key) {
      key = await publishableApiKeyService.create({
        title: keyName,
        sales_channel_ids: [channel.id],
      });
    }
  }

  logger.info("Finished seeding regions, storefronts, and products.");
}