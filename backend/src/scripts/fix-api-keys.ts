import { ExecArgs } from "@medusajs/framework/types";
import { 
  ContainerRegistrationKeys, 
  Modules,
} from "@medusajs/framework/utils";

export default async function fixApiKeys({ container }: ExecArgs): Promise<void> {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER);
  const remoteLink = container.resolve(ContainerRegistrationKeys.REMOTE_LINK);
  
  // Module services
  const apiKeyModuleService = container.resolve(Modules.API_KEY);
  const salesChannelModuleService = container.resolve(Modules.SALES_CHANNEL);
  const storeModuleService = container.resolve(Modules.STORE);

  try {
    // Get the store and its default sales channel
    const stores = await storeModuleService.listStores();
    if (stores.length === 0) {
      logger.error("No store found");
      return;
    }
    
    const store = stores[0];
    logger.info(`Store: ${store.id}, default_sales_channel_id: ${store.default_sales_channel_id}`);
    
    // Get the default sales channel
    const defaultSalesChannel = await salesChannelModuleService.retrieveSalesChannel(
      store.default_sales_channel_id
    );
    logger.info(`Default sales channel: ${defaultSalesChannel.id} - ${defaultSalesChannel.name}`);
    
    // Get the Webshop API key
    const webshopKeys = await apiKeyModuleService.listApiKeys({ 
      title: "Webshop" 
    });
    
    if (webshopKeys.length === 0) {
      logger.error("Webshop API key not found");
      return;
    }
    
    const webshopKey = webshopKeys[0];
    logger.info(`Webshop API key: ${webshopKey.id}`);
    
    // Create the link using the correct format
    try {
      await remoteLink.create([
        {
          [Modules.API_KEY]: {
            api_key_id: webshopKey.id,
          },
          [Modules.SALES_CHANNEL]: {
            sales_channel_id: defaultSalesChannel.id,
          },
        },
      ]);
      logger.info(`Successfully linked API key ${webshopKey.id} to sales channel ${defaultSalesChannel.id}`);
    } catch (linkError) {
      // Try alternative method
      logger.warn(`Direct link failed: ${linkError}`);
      
      // Try using the link method with different parameters
      try {
        await remoteLink.create({
          [Modules.API_KEY]: {
            api_key_id: webshopKey.id,
          },
          [Modules.SALES_CHANNEL]: {
            sales_channel_id: defaultSalesChannel.id,
          },
        });
        logger.info(`Successfully linked API key using alternative method`);
      } catch (altError) {
        logger.error(`Alternative link method also failed: ${altError}`);
        
        // Manual creation approach - use the database directly
        const query = container.resolve(ContainerRegistrationKeys.QUERY);
        try {
          await query.raw(`
            INSERT INTO api_key_sales_channel (api_key_id, sales_channel_id) 
            VALUES ('${webshopKey.id}', '${defaultSalesChannel.id}')
            ON CONFLICT DO NOTHING
          `);
          logger.info(`Successfully created link via direct SQL`);
        } catch (sqlError) {
          logger.error(`SQL approach failed: ${sqlError}`);
        }
      }
    }
    
  } catch (error) {
    logger.error(`Error: ${error}`);
  }
}