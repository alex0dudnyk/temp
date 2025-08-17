import { ExecArgs } from "@medusajs/framework/types";
import { 
  ContainerRegistrationKeys, 
  Modules,
} from "@medusajs/framework/utils";

export default async function linkApiKey({ container }: ExecArgs): Promise<void> {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER);
  const query = container.resolve(ContainerRegistrationKeys.QUERY);
  
  // Module services
  const apiKeyModuleService = container.resolve(Modules.API_KEY);
  const salesChannelModuleService = container.resolve(Modules.SALES_CHANNEL);
  const storeModuleService = container.resolve(Modules.STORE);

  try {
    // Get all available information
    const stores = await storeModuleService.listStores();
    const salesChannels = await salesChannelModuleService.listSalesChannels();
    const apiKeys = await apiKeyModuleService.listApiKeys();
    
    logger.info(`Found ${stores.length} stores`);
    logger.info(`Found ${salesChannels.length} sales channels`);
    logger.info(`Found ${apiKeys.length} API keys`);
    
    if (stores.length > 0) {
      const store = stores[0];
      logger.info(`Store: ${store.id}, default_sales_channel_id: ${store.default_sales_channel_id}`);
    }
    
    salesChannels.forEach(sc => {
      logger.info(`Sales Channel: ${sc.id} - ${sc.name}`);
    });
    
    apiKeys.forEach(key => {
      logger.info(`API Key: ${key.id} - ${key.title} (${key.type})`);
    });
    
    // Try to directly query the link table structure
    try {
      const linkQuery = await query.graph({
        entity: "api_key_sales_channel",
        fields: ["*"],
      });
      logger.info(`Found ${linkQuery.length} existing API key-sales channel links`);
    } catch (linkError) {
      logger.info(`Could not query links: ${linkError}`);
    }
    
  } catch (error) {
    logger.error(`Error: ${error}`);
  }
}