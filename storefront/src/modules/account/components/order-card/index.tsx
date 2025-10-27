"use client"

import { convertToLocale } from "@/lib/util/money"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import CalendarIcon from "@/modules/common/icons/calendar"
import DocumentIcon from "@/modules/common/icons/document"
import { HttpTypes } from "@medusajs/types"
import { Button, clx, Container } from "@medusajs/ui"
import Image from "next/image"
import { useMemo } from "react"
import { useTheme } from "@/lib/context/theme-context"

type OrderCardProps = {
  order: HttpTypes.StoreOrder
}

const OrderCard = ({ order }: OrderCardProps) => {
  const { colors } = useTheme()

  const createdAt = new Date(order.created_at)
  const numberOfLines = useMemo(() => {
    return (
      order.items?.reduce((acc, item) => {
        return acc + item.quantity
      }, 0) ?? 0
    )
  }, [order])

  return (
    <>
      <div
        className="flex small:flex-row flex-col p-[15px] rounded-[20px] small:justify-between small:items-center gap-y-2 items-start border"
        style={{ backgroundColor: colors.cardBg, borderColor: colors.cardBorder }}
      >
        <div className="flex gap-x-10 w-[205px]">
          <div className="flex rounded-[20px]" style={{ backgroundColor: `hsl(from ${colors.accentDark} h s l / 0.1)` }}>
            <Image
              src="/coin.png"
              alt="Coins"
              className="h-full w-full object-cover object-center"
              draggable={false}
              // quality={0}
              width={60}
              height={60}
            />
          </div>

          <div className="flex items-center">
            <span data-testid="order-display-id">No. {order.display_id}</span>
          </div>
        </div>

          <div
            className="flex items-center"
            data-testid="order-created-at"
          >
            {createdAt.toLocaleDateString("en-GB", {
              year: "numeric",
              month: "numeric",
              day: "numeric",
            })}
          </div>

        <div className="flex gap-x-4 small:divide-x divide-gray-200 small:justify-normal justify-between w-full small:w-auto">
          <div className="flex items-center text-ui-fg-base">
            <span className="px-2" data-testid="order-amount">
              {convertToLocale({
                amount: order.total,
                currency_code: order.currency_code,
              })}
            </span>
            {"·"}
            <span className="px-2">{`${numberOfLines} ${
              numberOfLines > 1 ? "items" : "item"
            }`}</span>
          </div>

          {/*<div className="flex items-center gap-x-2 pl-4">*/}
            {/* <Button
              data-testid="card-details-link"
              variant="secondary"
              className="rounded-full text-xs"
            >
              Export to PDF
            </Button> */}
            {/*<LocalizedClientLink href={`/account/orders/details/${order.id}`}>*/}
            {/*  <Button*/}
            {/*    data-testid="card-details-link"*/}
            {/*    variant="secondary"*/}
            {/*    className="rounded-full text-xs"*/}
            {/*  >*/}
            {/*    Details*/}
            {/*  </Button>*/}
            {/*</LocalizedClientLink>*/}
          {/*</div>*/}
        </div>
      </div>
    </>
  )
}

export default OrderCard
