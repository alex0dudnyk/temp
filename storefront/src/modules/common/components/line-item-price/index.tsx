import { useCart } from "@/lib/context/cart-context"
import { convertToLocale, convertToLocaleCurrent } from "@/lib/util/money"
import { HttpTypes } from "@medusajs/types"
import { Text, clx } from "@medusajs/ui"
import { useEffect, useRef } from "react"

type LineItemPriceProps = {
  item: HttpTypes.StoreCartLineItem | HttpTypes.StoreOrderLineItem
  style?: "default" | "tight"
  className?: string
  currencyCode: string
}

const LineItemPrice = ({
  item,
  style = "default",
  className,
  currencyCode,
}: LineItemPriceProps) => {
  const { isUpdatingCart } = useCart()
  const adjustmentsSum = (item.adjustments || []).reduce(
    (acc, adjustment) => adjustment.amount + acc,
    0
  )

  const quantity = Math.max(1, Number(item.quantity) || 1)
  const fallbackTotal = (item.unit_price || 0) * quantity
  const originalTotal = item.original_total ?? fallbackTotal
  const safeTotal = item.total ?? fallbackTotal

  const originalPrice = originalTotal / quantity
  const currentPrice = safeTotal / quantity - adjustmentsSum

  const previousPriceRef = useRef<number>(currentPrice)
  useEffect(() => {
    if (Number.isFinite(currentPrice)) {
      previousPriceRef.current = currentPrice
    }
  }, [currentPrice])

  const displayPrice = isUpdatingCart ? previousPriceRef.current : currentPrice

  const hasReducedPrice = currentPrice < originalPrice

  const convertToLocaleResult = convertToLocaleCurrent({
    amount: displayPrice,
    currency_code: currencyCode ?? "eur",
  })

  console.log("convertToLocaleCurrentResult", convertToLocaleResult)

  return (
    <Text
      className={clx("flex flex-col gap-x-2 text-white items-end", className)}
    >
      <span className="flex flex-col text-left">
        {hasReducedPrice && (
          <>
            <span
              className="line-through text-gray-400"
              data-testid="product-original-price"
            >
              {convertToLocale({
                amount: originalPrice,
                currency_code: currencyCode ?? "eur",
              })}
            </span>

            {style === "default" && (
              <span className="text-base-regular text-blue-400">
                -
                {convertToLocale({
                  amount: adjustmentsSum,
                  currency_code: currencyCode ?? "eur",
                })}
              </span>
            )}
          </>
        )}
        <div
          className="flex items-center justify-center gap-x-[10px]"
          data-testid="product-price"
        >
          <span className="font-bold text-[20px] text-[#05295E]">
            {convertToLocaleResult.amountFormatted}
          </span>
          <span className="font-bold text-[16px] !text-[rgba(0, 0, 0, 0.9)]">
            {convertToLocaleResult.currencySymbol}
          </span>
        </div>
      </span>
    </Text>
  )
}

export default LineItemPrice
