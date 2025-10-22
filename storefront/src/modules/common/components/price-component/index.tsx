import { useMemo } from "react"
import { convertToLocaleCurrent } from "@/lib/util/money"
import { Text } from "@medusajs/ui"

export const PriceComponent = ({
  amount,
  currency_code,
  textClassname="",
}: {
  amount: number
  currency_code: string
  textClassname?: string
}) => {
  const price = useMemo(() => {
    return convertToLocaleCurrent({ amount: amount ?? 0, currency_code })
  }, [amount, currency_code])

  return (
    <div
      className="flex items-center justify-center gap-x-[10px]"
      data-testid="product-price"
    >
      <Text className={`font-bold text-[20px] text-[#05295E] ${textClassname}`}>
        {price.amountFormatted}
      </Text>
      <Text className="font-bold text-[16px] !text-[rgba(0, 0, 0, 0.9)]">
        {price.currencySymbol}
      </Text>
    </div>
  )
}
