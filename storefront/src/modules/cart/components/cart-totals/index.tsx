"use client"

import { useMemo } from "react"
import { useCart } from "@/lib/context/cart-context"
import { convertToLocale, convertToLocaleCurrent } from "@/lib/util/money"
import { Divider, Text } from "@medusajs/ui"

const PriceComponent = ({
  amount,
  currency_code,
}: {
  amount: number
  currency_code: string
}) => {
  const price = useMemo(() => {
    return convertToLocaleCurrent({ amount: amount ?? 0, currency_code })
  }, [amount, currency_code])

  return (
    <div
      className="flex items-center justify-center gap-x-[10px]"
      data-testid="product-price"
    >
      <Text className="font-bold text-[20px] text-[#05295E]">
        {price.amountFormatted}
      </Text>
      <Text className="font-bold text-[16px] !text-[rgba(0, 0, 0, 0.9)]">
        {price.currencySymbol}
      </Text>
    </div>
  )
}

const CartTotals: React.FC = () => {
  const { isUpdatingCart, cart } = useCart()

  if (!cart) return null

  const {
    currency_code,
    total,
    item_subtotal,
    tax_total,
    shipping_total,
    discount_total,
    gift_card_total,
  } = cart

  return (
    <div className={"flex flex-col gap-y-[20px]"}>
      <div className="flex flex-col gap-y-[20px] txt-medium text-ui-fg-subtle ">
        <div className="flex items-center justify-between">
          <Text className="flex gap-x-1 items-center font-normal text-[14px]">
            Subtotal
          </Text>

          <PriceComponent amount={item_subtotal} currency_code={currency_code} />

          {/*<Text*/}
          {/*  data-testid="cart-item-subtotal"*/}
          {/*  data-value={item_subtotal || 0}*/}
          {/*>*/}
          {/*  {convertToLocale({ amount: item_subtotal ?? 0, currency_code })}*/}
          {/*</Text>*/}
        </div>

        {!!discount_total && (
          <div className="flex items-center justify-between">
            <Text>Discount</Text>
            <Text
              className="text-ui-fg-interactive"
              data-testid="cart-discount"
              data-value={discount_total || 0}
            >
              -{" "}
              {convertToLocale({ amount: discount_total ?? 0, currency_code })}
            </Text>
          </div>
        )}

        <div className="flex items-center justify-between">
          <Text>Shipping</Text>

          <PriceComponent amount={shipping_total} currency_code={currency_code}/>

          {/*<Text data-testid="cart-shipping" data-value={shipping_total || 0}>*/}
          {/*  {convertToLocale({ amount: shipping_total ?? 0, currency_code })}*/}
          {/*</Text>*/}
        </div>
        <div className="flex justify-between">
          <Text className="flex gap-x-1 items-center ">Taxes</Text>

          <PriceComponent amount={tax_total} currency_code={currency_code}/>

          {/*<Text data-testid="cart-taxes" data-value={tax_total || 0}>*/}
          {/*  {convertToLocale({ amount: tax_total ?? 0, currency_code })}*/}
          {/*</Text>*/}
        </div>
        {!!gift_card_total && (
          <div className="flex items-center justify-between">
            <Text>Gift card</Text>
            <Text
              className="text-ui-fg-interactive"
              data-testid="cart-gift-card-amount"
              data-value={gift_card_total || 0}
            >
              -{" "}
              {convertToLocale({ amount: gift_card_total ?? 0, currency_code })}
            </Text>
          </div>
        )}
      </div>

      <Divider />

      <div className="flex items-center justify-between text-ui-fg-base mb-2 txt-medium ">
        <Text className="font-medium">Total</Text>
        {isUpdatingCart ? (
          <div className="w-28 h-6 mt-[3px] bg-neutral-200 rounded-full animate-pulse" />
        ) : (
            <PriceComponent amount={total} currency_code={currency_code}/>
          // <Text
          //   className="txt-xlarge-plus"
          //   data-testid="cart-total"
          //   data-value={total || 0}
          // >
          //   {convertToLocale({ amount: total ?? 0, currency_code })}
          // </Text>
        )}
      </div>
    </div>
  )
}

export default CartTotals
