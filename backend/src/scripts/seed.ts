
import { ExecArgs } from "@medusajs/framework/types";
import { 
  ContainerRegistrationKeys, 
  Modules,
} from "@medusajs/framework/utils";
import { 
  createProductsWorkflow,
  createShippingOptionsWorkflow
} from "@medusajs/medusa/core-flows";

export default async function seedV1({ container }: ExecArgs): Promise<void> {
  // Services and utilities
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER);
  const query = container.resolve(ContainerRegistrationKeys.QUERY);
  
  // Module services
  const regionModuleService = container.resolve(Modules.REGION);
  const salesChannelModuleService = container.resolve(Modules.SALES_CHANNEL);
  const storeModuleService = container.resolve(Modules.STORE);
  const productModuleService = container.resolve(Modules.PRODUCT);
  const stockLocationModuleService = container.resolve(Modules.STOCK_LOCATION);
  const fulfillmentModuleService = container.resolve(Modules.FULFILLMENT);
  const apiKeyModuleService = container.resolve(Modules.API_KEY);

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

  // Create regions
  const regions = [];
  for (const r of regionData) {
    const existingRegions = await regionModuleService.listRegions({ name: r.name });
    let region = existingRegions.length > 0 ? existingRegions[0] : null;
    
    if (!region) {
      region = await regionModuleService.createRegions({
        name: r.name,
        currency_code: r.currency_code,
        countries: r.countries.map(c => c.iso_2),
      });
    }
    // @ts-ignore
    regions.push(region);
  }

  // 2. Sales Channels (storefronts)
  const salesChannels = [];
  for (const name of ["WAW2 Storefront", "FAFA Storefront"]) {
    const existingChannels = await salesChannelModuleService.listSalesChannels({ name });
    let sc = existingChannels.length > 0 ? existingChannels[0] : null;
    
    if (!sc) {
      sc = await salesChannelModuleService.createSalesChannels({
        name,
        is_disabled: false,
      });
    }
    // @ts-ignore
    salesChannels.push(sc);
  }
  const [waw2Channel, fafaChannel] = salesChannels;

  // 3. Store config
  try {
    const stores = await storeModuleService.listStores();
    if (stores.length > 0) {
      const store = stores[0];
      await storeModuleService.updateStores({
        id: store.id,
        default_sales_channel_id: waw2Channel.id,
        supported_currency_codes: ["usdt"],
        supported_languages: ["en", "ar", "uk"],
      });
      logger.info("Updated store configuration");
    } else {
      logger.info("No stores found to update");
    }
  } catch (error) {
    logger.warn("Could not update store configuration:", error);
  }

  // 4. Stock Location
  const existingLocations = await stockLocationModuleService.listStockLocations({ 
    name: "Primary Warehouse" 
  });
  let stockLocation = existingLocations.length > 0 ? existingLocations[0] : null;
  
  if (!stockLocation) {
    stockLocation = await stockLocationModuleService.createStockLocations({
      name: "Primary Warehouse",
      address: {
        address_1: "Frankfurt Warehouse",
        country_code: "de",
        city: "Frankfurt",
        postal_code: "60311",
      },
    });
  }

  // 5. Products using workflows
  const productsData = [
    {
      title: "WAW2 Gold",
      handle: "waw2-gold",
      description: "Gold for WAW2 Game",
      status: "published",
      options: [{ title: "Amount", values: ["1000", "5000"] }],
      variants: [
        {
          title: "1000 Gold",
          sku: "WAW2-1000",
          options: { Amount: "1000" },
          prices: [{ currency_code: "usdt", amount: 1000 }],
        },
        {
          title: "5000 Gold", 
          sku: "WAW2-5000",
          options: { Amount: "5000" },
          prices: [{ currency_code: "usdt", amount: 4500 }],
        },
      ],
      sales_channels: [{ id: waw2Channel.id }],
    },
    {
      title: "FAFA Gold",
      handle: "fafa-gold", 
      description: "Gold for FAFA Game",
      status: "published",
      options: [{ title: "Amount", values: ["1000", "5000"] }],
      variants: [
        {
          title: "1000 Gold",
          sku: "FAFA-1000",
          options: { Amount: "1000" },
          prices: [{ currency_code: "usdt", amount: 1200 }],
        },
        {
          title: "5000 Gold",
          sku: "FAFA-5000", 
          options: { Amount: "5000" },
          prices: [{ currency_code: "usdt", amount: 5000 }],
        },
      ],
      sales_channels: [{ id: fafaChannel.id }],
    },
  ];

  // Check if products already exist
  for (const productData of productsData) {
    const existingProducts = await productModuleService.listProducts({ 
      handle: productData.handle 
    });
    
    if (existingProducts.length === 0) {
      // @ts-ignore
      await createProductsWorkflow(container).run({
        input: { products: [productData] },
      });
      logger.info(`Created product: ${productData.title}`);
    } else {
      logger.info(`Product already exists: ${productData.title}`);
    }
  }

  // 6. Create a main publishable API key linked to default sales channel
  const mainKeyTitle = "main-storefront-key";
  const existingMainKeys = await apiKeyModuleService.listApiKeys({ title: mainKeyTitle });
  let mainApiKey;
  
  if (existingMainKeys.length === 0) {
    mainApiKey = await apiKeyModuleService.createApiKeys({
      title: mainKeyTitle,
      type: "publishable",
      created_by: "system",
    });
    logger.info(`Created main API key: ${mainKeyTitle}`);
    logger.info(`Use this publishable key in your storefront: ${mainApiKey.id}`);
  } else {
    mainApiKey = existingMainKeys[0];
    logger.info(`Main API key already exists: ${mainKeyTitle}`);
    logger.info(`Publishable key: ${mainApiKey.id}`);
  }
  
  // 7. Create individual storefront keys  
  for (const [channel, keyName] of [
    [waw2Channel, "waw2-storefront-key"],
    [fafaChannel, "fafa-storefront-key"],
  ] as const) {
    const existingKeys = await apiKeyModuleService.listApiKeys({ title: keyName });
    let apiKey;
    
    if (existingKeys.length === 0) {
      apiKey = await apiKeyModuleService.createApiKeys({
        title: keyName,
        type: "publishable",
        created_by: "system",
      });
      logger.info(`Created API key: ${keyName} - ${apiKey.id}`);
    } else {
      apiKey = existingKeys[0];
      logger.info(`API key already exists: ${keyName} - ${apiKey.id}`);
    }
  }

  logger.info("Finished seeding regions, storefronts, and products.");
}