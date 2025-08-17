import { ExecArgs } from "@medusajs/framework/types";
import { 
  ContainerRegistrationKeys, 
  Modules,
} from "@medusajs/framework/utils";

export default async function createLinkedKey({ container }: ExecArgs): Promise<void> {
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
    
    logger.info(`Using sales channel: ${defaultSalesChannel.id} - ${defaultSalesChannel.name}`);
    
    // Create a new publishable key with sales channel association
    const newKey = await apiKeyModuleService.createApiKeys({
      title: "Storefront Key",
      type: "publishable",
      created_by: "system",
    });
    
    logger.info(`Created API key: ${newKey.id}`);
    
    // Try the direct SQL approach to link them
    try {
      // Use raw database connection to create the link
      const { Client } = require('pg');
      const client = new Client({
        connectionString: 'postgresql://medusa_user:medusa_password@localhost:5432/medusa_db'
      });
      
      await client.connect();
      
      // Create the link table if it doesn't exist and insert the relationship
      await client.query(`
        CREATE TABLE IF NOT EXISTS api_key_sales_channel (
          api_key_id varchar(255) NOT NULL,
          sales_channel_id varchar(255) NOT NULL,
          PRIMARY KEY (api_key_id, sales_channel_id)
        );
      `);
      
      await client.query(
        'INSERT INTO api_key_sales_channel (api_key_id, sales_channel_id) VALUES ($1, $2) ON CONFLICT DO NOTHING',
        [newKey.id, defaultSalesChannel.id]
      );
      
      await client.end();
      
      logger.info(`✅ Successfully linked API key to sales channel`);
      logger.info(`✅ Use this key in your storefront: ${newKey.id}`);
      
    } catch (dbError) {
      logger.error(`Database linking failed: ${dbError}`);
    }
    
  } catch (error) {
    logger.error(`Error: ${error}`);
  }
}