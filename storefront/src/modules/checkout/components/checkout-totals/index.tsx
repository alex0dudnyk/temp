"use client"

import { convertToLocale } from "@/lib/util/money"
import { PriceComponent } from "@/modules/common/components"
import { B2BCart, B2BOrder } from "@/types"
import { Divider, Text } from "@medusajs/ui"
import React from "react"

const CheckoutTotals: React.FC<{
  cartOrOrder: B2BCart | B2BOrder
}> = ({ cartOrOrder }) => {
  if (!cartOrOrder) return null

  const {
    currency_code,
    total,
    item_subtotal,
    tax_total,
    shipping_total,
    discount_total,
    gift_card_total,
  } = cartOrOrder

  return (
    <div className="flex flex-col gap-y-[20px]">
      <div className="flex flex-col gap-y-2 txt-medium text-ui-fg-subtle ">
        <div className="flex items-center justify-between">
          <span className="flex gap-x-1 items-center grey-text">Subtotal</span>
          <Text
            data-testid="cart-item-subtotal"
            data-value={item_subtotal || 0}
          >
            <PriceComponent
              amount={item_subtotal}
              currency_code={currency_code}
              textClassname={"!text-[16px]"}
            />
            {/*{convertToLocale({ amount: item_subtotal ?? 0, currency_code })}*/}
          </Text>
        </div>
        {!!discount_total && (
          <div className="flex items-center justify-between">
            <span className="grey-text">Discount</span>
            <Text
              className="text-ui-fg-interactive"
              data-testid="cart-discount"
              data-value={discount_total || 0}
            >
              -{" "}
              <PriceComponent
                amount={discount_total}
                currency_code={currency_code}
                textClassname={"!text-[16px]"}
              />
              {/*
              {convertToLocale({ amount: discount_total ?? 0, currency_code })}*/}
            </Text>
          </div>
        )}
        <div className="flex justify-between">
          <span className="flex gap-x-1 items-center grey-text">
            Payment Fee
          </span>
          <Text data-testid="cart-taxes" data-value={tax_total || 0}>
            <PriceComponent
              amount={tax_total}
              currency_code={currency_code}
              textClassname={"!text-[16px]"}
            />
            {/*{convertToLocale({ amount: tax_total ?? 0, currency_code })}*/}
          </Text>
        </div>
        <div className="flex items-center justify-between">
          <span className="grey-text">Delivery</span>
          <Text data-testid="cart-shipping" data-value={shipping_total || 0}>
            <PriceComponent
              amount={shipping_total}
              currency_code={currency_code}
              textClassname={"!text-[16px]"}
            />
            {/*{convertToLocale({ amount: shipping_total ?? 0, currency_code })}*/}
          </Text>
        </div>
        {!!gift_card_total && (
          <div className="flex items-center justify-between">
            <span className="grey-text">Gift card</span>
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
      <Divider className="my-2" />
      <div className="flex items-center justify-between text-ui-fg-base mb-2 txt-medium ">
        <span className="font-medium text-[14px] grey-text">Total</span>
        <Text
          className="txt-xlarge-plus"
          data-testid="cart-total"
          data-value={total || 0}
        >
          <PriceComponent amount={total} currency_code={currency_code} />
          {/*  {convertToLocale({ amount: total ?? 0, currency_code })}*/}
        </Text>
      </div>
    </div>
  )
}

export default CheckoutTotals
