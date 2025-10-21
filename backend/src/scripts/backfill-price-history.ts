import type { AdminPrice, RemoteQueryFunction } from "@medusajs/framework/types";
import { ExecArgs } from "@medusajs/framework/types";
import { ContainerRegistrationKeys } from "@medusajs/framework/utils";
import { PRICE_HISTORY_MODULE } from "../modules/price-history";
import PriceHistoryService from "../modules/price-history/service";

type BackfillInput = {
  variants: string[]
}

export default async function backfillPriceHistory({ container, args }: ExecArgs): Promise<void> {
  const logger = container.resolve(ContainerRegistrationKeys.LOGGER)
  const svc = container.resolve<PriceHistoryService>(PRICE_HISTORY_MODULE)
  const query = container.resolve<RemoteQueryFunction>(ContainerRegistrationKeys.QUERY)

  // Parse args: expect variant IDs as args: var_1 var_2 ...
  const variantIds = (args as string[]) ?? []

  if (!variantIds.length) {
    logger.info("No variants provided. Pass { variants: [variantId, ...] } in script context.")
    return
  }

  for (const variantId of variantIds) {
    try {
      const baseAmount = await getBasePriceAmount(query, variantId, logger)
      if (baseAmount == null) {
        continue
      }

      const records = buildSevenDaysHistoryWithNow(baseAmount)

      // Attach variant_id and write
      const toCreate = records.map((r) => ({ variant_id: variantId, amount: r.amount, created_at: r.created_at as any }))
      await svc.createVariantPriceHistories(toCreate as any)

      logger.info(`Backfilled ${toCreate.length} record(s) for variant ${variantId}`)
    } catch (e) {
      logger.error(`Error backfilling variant ${variantId}: ${e}`)
    }
  }
}

async function getBasePriceAmount(
  query: RemoteQueryFunction,
  variantId: string,
  logger: any
): Promise<number | null> {
  type VariantWithPrices = { id: string; prices: (AdminPrice & { rules_count: number })[] }
  const { data } = (await query.graph({
    entity: "variant",
    fields: ["id", "prices.*"],
    filters: { id: variantId },
  })) as unknown as { data: VariantWithPrices[] }

  const variant = data?.[0]
  if (!variant) {
    logger.info(`Skip variant ${variantId}: variant not found`)
    return null
  }
  const base = variant.prices?.find((p) => (p as any).rules_count === 0)
  if (!base) {
    logger.info(
      `Skip variant ${variantId}: no base price found. Prices: ${JSON.stringify(
        variant.prices ?? [],
        null,
        2
      )}`
    )
    return null
  }
  return base.amount
}

function buildSevenDaysHistoryWithNow(latestAmount: number): Array<{ amount: number; created_at: Date }> {
  const out: Array<{ amount: number; created_at: Date }> = []

  // Generate past 7 days, two points per day (around 10:00 and 18:00 with ±1h jitter)
  const anchors = [10, 18]
  const now = new Date()

  for (let d = 7; d >= 1; d--) {
    anchors.forEach((h) => {
      const jitterMinutes = randomInt(-60, 60)
      const when = new Date(now)
      when.setDate(now.getDate() - d)
      when.setHours(h, 0, 0, 0)
      when.setMinutes(when.getMinutes() + jitterMinutes)

      // Vary within ±12% around the latest amount for clearer deltas
      const varied = varyAround(latestAmount, 0.12)
      out.push({ amount: varied, created_at: when })
    })
  }

  // Add "now" as the newest (exact current base price)
  out.push({ amount: latestAmount, created_at: new Date() })

  return out
}

function varyAround(center: number, pct: number): number {
  const delta = Math.max(1, Math.floor(center * pct))
  let varied = center + randomInt(-delta, delta)
  if (varied === center) {
    // Nіколи не дорівнює точно центру, зсунемо на мінімум 1
    varied += randomInt(-5, 5) || 1
  }
  return Math.max(1, Math.round(varied))
}

function randomInt(minInclusive: number, maxInclusive: number): number {
  const min = Math.ceil(minInclusive)
  const max = Math.floor(maxInclusive)
  return Math.floor(Math.random() * (max - min + 1)) + min
}
