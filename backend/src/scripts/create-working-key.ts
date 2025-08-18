import { ExecArgs } from "@medusajs/framework/types";
import { 
  ContainerRegistrationKeys, 
  Modules,
} from "@medusajs/framework/utils";

export default async function createWorkingKey({ container }: ExecArgs): Promise<void> {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER);
  
  // Module services
  const apiKeyModuleService = container.resolve(Modules.API_KEY);
  const salesChannelModuleService = container.resolve(Modules.SALES_CHANNEL);
  const storeModuleService = container.resolve(Modules.STORE);

  try {
    // Get the store and its default sales channel
    const stores = await storeModuleService.listStores();
    const store = stores[0];
    const defaultSalesChannel = await salesChannelModuleService.retrieveSalesChannel(
      store.default_sales_channel_id
    );
    
    logger.info(`Working with store: ${store.id}`);
    logger.info(`Default sales channel: ${defaultSalesChannel.id} - ${defaultSalesChannel.name}`);
    
    // Delete existing keys and create a fresh one
    const existingKeys = await apiKeyModuleService.listApiKeys();
    logger.info(`Found ${existingKeys.length} existing keys`);
    
    // Create a new publishable key with a specific ID that we'll link
    const newKey = await apiKeyModuleService.createApiKeys({
      title: "storefront-key-working",
      type: "publishable",
      created_by: "system",
    });
    
    logger.info(`Created new API key: ${newKey.id}`);
    
    // Try to manually insert the link into the database using knex
    try {
      const knex = container.resolve("db");
      
      // First check if the table exists
      const hasTable = await knex.schema.hasTable('api_key_sales_channel');
      logger.info(`api_key_sales_channel table exists: ${hasTable}`);
      
      if (hasTable) {
        await knex('api_key_sales_channel')
          .insert({
            api_key_id: newKey.id,
            sales_channel_id: defaultSalesChannel.id,
          })
          .onConflict(['api_key_id', 'sales_channel_id'])
          .ignore();
        
        logger.info(`Successfully inserted link via knex`);
      } else {
        // Try to create the table and insert
        await knex.schema.createTable('api_key_sales_channel', (table) => {
          table.string('api_key_id').notNullable();
          table.string('sales_channel_id').notNullable();
          table.primary(['api_key_id', 'sales_channel_id']);
        });
        
        await knex('api_key_sales_channel').insert({
          api_key_id: newKey.id,
          sales_channel_id: defaultSalesChannel.id,
        });
        
        logger.info(`Created table and inserted link`);
      }
      
      logger.info(`✅ Use this API key in your storefront: ${newKey.id}`);
      
    } catch (dbError) {
      logger.error(`Database approach failed: ${dbError}`);
    }
    
  } catch (error) {
    logger.error(`Error: ${error}`);
  }
}