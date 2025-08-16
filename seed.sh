#!/usr/bin/env bash
set -euo pipefail

# -------- configurable env (override via export or .env) ----------
: "${ADMIN_EMAIL:=admin@example.com}"
: "${ADMIN_PASSWORD:=supersecret}"
: "${SHOP_NAME:=YourGoldik}"
: "${SHOP_HANDLE:=yourgoldik}"
: "${SHOP_FEE_PERCENT:=10}"          # percent fee taken from order subtotal
: "${SHOP_THEME:=yourgoldik-dark}"   # arbitrary theme key your frontend understands
: "${SHOP_CURRENCY:=usd}"            # or "eur", etc.

echo "▶ Running DB migrations…"
npx medusa db:migrate

echo "▶ Ensuring admin user exists…"
# Creates an admin user for Medusa Admin UI
npx medusa user -e "$ADMIN_EMAIL" -p "$ADMIN_PASSWORD" || true
# (CLI creates an admin user; re-running is safe)  # docs example, CLI syntax.  [oai_citation:0‡docs.test.tglsupplies.com](https://docs.test.tglsupplies.com/admin/quickstart/?utm_source=chatgpt.com) [oai_citation:1‡docs.test.tglsupplies.com](https://www.docs.test.tglsupplies.com/cli/reference/?utm_source=chatgpt.com)

# -------- write the TS seed (idempotent) ----------
mkdir -p ./src/scripts ./src/subscribers

cat > ./src/scripts/seed-initial.ts <<'TS'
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
TS

# -------- optional: fee subscriber (computes fee on order.placed) ----------
cat > ./src/subscribers/order-fee.ts <<'TS'
import type { SubscriberArgs, SubscriberConfig } from "@medusajs/medusa"

/**
 * Calculates and stores a platform/vendor fee on order placement.
 * Reads the order's sales channel, then uses salesChannel.metadata.fee_percent.
 * Stores fee in order.metadata.platform_fee_cents.
 * Event name reference (order.placed) from v2 events docs.  [oai_citation:6‡GitHub](https://github.com/medusajs/medusa/issues/10884?utm_source=chatgpt.com)
 */
export default async function orderPlacedFee({
  event: { data },
  container,
}: SubscriberArgs<{ id: string }>) {
  const orderId = data.id
  const { Modules } = await import("@medusajs/utils")
  const order = container.resolve(Modules.ORDER)
  const salesChannel = container.resolve(Modules.SALES_CHANNEL)

  // get order with totals + sales channel
  const o = await order.retrieveOrder(orderId, { relations: ["sales_channel"] })
  if (!o) return

  const scId = (o as any).sales_channel_id || (o as any).sales_channel?.id
  if (!scId) return

  const sc = await salesChannel.retrieveSalesChannel(scId)
  const feePct = Number(sc?.metadata?.fee_percent ?? 0)
  if (!feePct) return

  // subtotal could be on o.summary or o.currency prices depending on your setup; fallback simple calculation.
  const subtotal = Number((o as any).subtotal ?? 0)
  const fee = Math.round((subtotal * feePct) / 100)

  // persist to order metadata
  await order.updateOrders([{ id: orderId, metadata: { ...(o as any).metadata, platform_fee_cents: fee, platform_fee_percent: feePct } }])
}

// subscribe to order.placed
export const config: SubscriberConfig = { event: "order.placed" }
TS

# -------- run the seed ----------
echo "▶ Seeding shop & products…"
ADMIN_EMAIL="$ADMIN_EMAIL" ADMIN_PASSWORD="$ADMIN_PASSWORD" SHOP_NAME="$SHOP_NAME" SHOP_HANDLE="$SHOP_HANDLE" SHOP_THEME="$SHOP_THEME" SHOP_FEE_PERCENT="$SHOP_FEE_PERCENT" SHOP_CURRENCY="$SHOP_CURRENCY" \
  npx medusa exec ./src/scripts/seed-initial.ts

echo "✅ Done. Admin: $ADMIN_EMAIL  | Shop: $SHOP_NAME ($SHOP_HANDLE) | Fee: ${SHOP_FEE_PERCENT}% | Theme: $SHOP_THEME"