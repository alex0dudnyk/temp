import type { ExecArgs } from "@medusajs/framework/types"
import { Modules } from "@medusajs/utils"            // prefer Modules over ModuleRegistrationName in v2.9+  [oai_citation:2‡docs.medusajs.com](https://docs.medusajs.com/v1/modules/sales-channels/storefront/use-sales-channels?utm_source=chatgpt.com)

/**
 * Idempotent seed: creates a Sales Channel (shop), two digital products,
 * attaches metadata (theme, fee, owner), and (optionally) links products to the shop.
 * Run with: npx medusa exec ./src/scripts/seed-initial.ts
 */
export default async function seed({ container, logger, env }: ExecArgs) {
  const product = container.resolve(Modules.PRODUCT)          // IProductModuleService
  const salesChannel = container.resolve(Modules.SALES_CHANNEL) // ISalesChannelModuleService
  // Publishable/API keys are handy later for storefront scoping, but optional here
  // const apiKey = container.resolve(Modules.API_KEY)         // IApiKeyModuleService

  const ADMIN_EMAIL = process.env.ADMIN_EMAIL || "admin@example.com"
  const SHOP_NAME   = process.env.SHOP_NAME   || "YourGoldik"
  const SHOP_HANDLE = process.env.SHOP_HANDLE || "yourgoldik"
  const SHOP_THEME  = process.env.SHOP_THEME  || "yourgoldik-dark"
  const SHOP_FEE    = Number(process.env.SHOP_FEE_PERCENT || 10)
  const CURRENCY    = (process.env.SHOP_CURRENCY || "usd").toLowerCase()

  // 1) Upsert sales channel (our "shop instance")
  const [existingChannels] = await salesChannel.listAndCountSalesChannels({ handle: SHOP_HANDLE })
  const shop =
    existingChannels > 0
      ? (await salesChannel.listSalesChannels({ handle: SHOP_HANDLE })).at(0)!
      : (await salesChannel.createSalesChannels([{
          name: SHOP_NAME,
          handle: SHOP_HANDLE,
          is_disabled: false,
          metadata: {
            theme: SHOP_THEME,
            fee_percent: SHOP_FEE,          // used by our order fee subscriber
            owner_email: ADMIN_EMAIL
          }
        }]))[0]

  // 2) Upsert two digital products
  //    (Use metadata.is_digital=true as per digital-products recipe; real delivery handled by your module/workflows)  [oai_citation:3‡docs.medusajs.com](https://docs.medusajs.com/resources/recipes/digital-products?utm_source=chatgpt.com)
  const want = [
    {
      handle: "goldik-pro-tips",
      title: "Goldik Pro Tips (eBook/PDF)",
      description: "Advanced strategies guide in PDF.",
      status: "published",
      type: "digital",
      metadata: { is_digital: true },
      // One simple variant with a price in your currency
      variants: [{
        title: "Default",
        sku: "GOLDIK-PRO-PDF",
        prices: [{ amount: 1990, currency_code: CURRENCY }],  // $19.90 (or currency)
        options: []
      }]
    },
    {
      handle: "goldik-voice-pack",
      title: "Goldik Voice Pack (WAV/MP3)",
      description: "Custom sound/voice pack download.",
      status: "published",
      type: "digital",
      metadata: { is_digital: true },
      variants: [{
        title: "Default",
        sku: "GOLDIK-VOICE",
        prices: [{ amount: 4990, currency_code: CURRENCY }],
        options: []
      }]
    }
  ]

  const createdIds: string[] = []

  for (const p of want) {
    // If product exists, skip create (keep idempotent)
    const [count] = await product.listAndCount({ handle: p.handle })
    if (count > 0) {
      const existing = (await product.list({ handle: p.handle }, { relations: ["variants", "variants.prices"] }))[0]
      createdIds.push(existing.id)
      continue
    }
    const created = await product.createProducts([p])  // product module programmatic creation (v2)  [oai_citation:4‡bqst.fr](https://www.bqst.fr/medusa-v2-product-availability-module/?utm_source=chatgpt.com)
    createdIds.push(created[0].id)
  }

  // 3) Make products available in the shop's sales channel
  //    In v2, product↔sales-channel availability is a stored link; manage it via Link utilities or Admin API batch add.  [oai_citation:5‡docs.medusajs.com](https://docs.medusajs.com/resources/commerce-modules/sales-channel/links-to-other-modules)
  try {
    // If you have a helper in your project to link products to a sales channel, use it here.
    // Otherwise, quick Admin API call works while we’re inside the same backend (bearer cookie session).
    // NOTE: This block assumes the server allows local authenticated execution. If not, replace with your own link helper.
    const base = process.env.BACKEND_URL || "http://localhost:9000"
    // create a short-lived API token by logging in; or if you have a fixed ADMIN API token, use it.
    // For simplicity, attempt cookie session with username/password (requires auth cookie endpoints enabled).
    const email = ADMIN_EMAIL
    const password = process.env.ADMIN_PASSWORD || "supersecret"
    const fetch = (await import("node-fetch")).default as any

    const loginRes = await fetch(`${base}/admin/auth`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ email, password })
    })
    if (loginRes.ok) {
      const cookie = loginRes.headers.get("set-cookie")
      // batch add products to sales channel
      await fetch(`${base}/admin/sales-channels/${shop.id}/products/batch`, {
        method: "POST",
        headers: { "content-type": "application/json", cookie: cookie || "" },
        body: JSON.stringify({ add: createdIds.map((id) => id) })
      })
    } else {
      ;(logger || console).warn("Could not authenticate to Admin API; product↔channel linking was skipped.")
    }
  } catch (e) {
    ;(logger || console).warn("Linking products to sales channel skipped (no Admin API session). Handle linking in your code/workflows. Details:", e)
  }

  ;(logger || console).info("Seed complete.", {
    sales_channel: { id: shop.id, handle: shop.handle, fee: shop.metadata?.fee_percent, theme: shop.metadata?.theme },
    products: createdIds
  })
}
