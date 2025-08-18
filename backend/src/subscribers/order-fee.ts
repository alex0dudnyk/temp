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
