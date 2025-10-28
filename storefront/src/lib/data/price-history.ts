import { VariantPriceHistory } from "@/types/price-history"
import { sdk } from "../config"

export async function getPriceHistoryByVariantIds(variantIds: string[]) {
  if (!variantIds?.length) return {} as Record<string, VariantPriceHistory[]>
  const query = variantIds
    .map((id) => `variant_id[]=${encodeURIComponent(id)}`)
    .join("&")
  const res = (await sdk.client.fetch(`/store/price-history?${query}`, {
    method: "GET",
  })) as { price_history: Record<string, VariantPriceHistory[]> }
  const grouped = ((res as any)?.price_history || {}) as Record<
    string,
    VariantPriceHistory[]
  >

  // Build 30-day window keys (oldest first, last element is today)
  const today = new Date()
  const dayKeys: string[] = []
  for (let i = 29; i >= 0; i--) {
    const d = new Date(today.getTime() - i * 24 * 60 * 60 * 1000)
    dayKeys.push(d.toISOString().slice(0, 10))
  }

  const result: Record<string, VariantPriceHistory[][]> = {}

  for (const vid of Object.keys(grouped)) {
    const records = grouped[vid] || []

    // Group records by YYYY-MM-DD (UTC)
    const byDay: Record<string, VariantPriceHistory[]> = {}
    for (const r of records) {
      const k = new Date(r.created_at).toISOString().slice(0, 10)
      if (!byDay[k]) byDay[k] = []
      byDay[k].push(r)
    }

    // Produce 30 buckets, empty array when no records on that day
    result[vid] = dayKeys.map((k) => byDay[k] ?? [])
  }

  return result
}
