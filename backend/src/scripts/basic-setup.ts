import { ExecArgs } from "@medusajs/framework/types"
import { 
  ContainerRegistrationKeys, 
  Modules,
} from "@medusajs/framework/utils"
import { createApiKeysWorkflow } from "@medusajs/medusa/core-flows"

export default async function basicSetup({ container }: ExecArgs): Promise<void> {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER)
  
  try {
    // Get services
    const regionModuleService = container.resolve(Modules.REGION)
    const salesChannelModuleService = container.resolve(Modules.SALES_CHANNEL)
    const storeModuleService = container.resolve(Modules.STORE)
    const currencyModuleService = container.resolve(Modules.CURRENCY)

    logger.info("Setting up basic store structure...")

    // Create USD currency if it doesn't exist
    const currencies = await currencyModuleService.listCurrencies({ code: "usd" })
    if (currencies.length === 0) {
      await currencyModuleService.createCurrencies({
        code: "usd",
        symbol: "$",
        name: "US Dollar",
      })
      logger.info("Created USD currency")
    }

    // Create a basic region
    let regions = await regionModuleService.listRegions({ name: "United States" })
    let region
    if (regions.length === 0) {
      region = await regionModuleService.createRegions({
        name: "United States",
        currency_code: "usd",
        countries: ["us"]
      })
      logger.info("Created US region")
    } else {
      region = regions[0]
    }

    // Get or create store
    const stores = await storeModuleService.listStores()
    let store
    if (stores.length === 0) {
      store = await storeModuleService.createStores({
        name: "Medusa Store",
        supported_currencies: [{ currency_code: "usd" }],
        default_region_id: region.id,
      })
      logger.info("Created store")
    } else {
      store = stores[0]
      logger.info("Using existing store")
    }

    // Get default sales channel
    const salesChannels = await salesChannelModuleService.listSalesChannels()
    let salesChannel
    if (salesChannels.length === 0) {
      salesChannel = await salesChannelModuleService.createSalesChannels({
        name: "Default Sales Channel",
        description: "Created by default",
      })
      logger.info("Created default sales channel")
    } else {
      salesChannel = salesChannels[0]
      logger.info(`Using existing sales channel: ${salesChannel.name}`)
    }

    // Create a publishable API key with sales channel
    const { result } = await createApiKeysWorkflow(container).run({
      input: {
        api_keys: [{
          type: "publishable",
          title: "Default Store Key",
          created_by: "system",
          sales_channels: [{ id: salesChannel.id }]
        }]
      }
    })
    
    const apiKey = result[0]
    logger.info(`✅ Created publishable API key: ${apiKey.id}`)
    logger.info(`✅ Linked to sales channel: ${salesChannel.name}`)
    logger.info(`✅ Use this key in your storefront: ${apiKey.id}`)

    // Test the API key
    logger.info("Testing API key...")
    const response = await fetch(`http://localhost:9000/store/regions`, {
      headers: {
        "x-publishable-api-key": apiKey.id,
      },
    })
    
    if (response.ok) {
      logger.info("✅ API key test successful!")
    } else {
      logger.warn("⚠️ API key test failed, but this might be normal during setup")
    }
    
  } catch (error) {
    logger.error(`Error: ${error}`)
    throw error
  }
}