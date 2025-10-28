import { convertToLocale } from "@/lib/util/money"
import { HttpTypes } from "@medusajs/types"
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

  console.log("OrderCard", order)

  return (
    <>
      <div
        className="flex small:flex-row flex-col p-[15px] rounded-[20px] small:justify-between small:items-center gap-y-2 items-start border"
        style={{
          backgroundColor: colors.cardBg,
          borderColor: colors.cardBorder,
        }}
      >
        <div className="flex items-center gap-x-10 w-[205px]">
          <div
            className="flex rounded-[20px] w-[60px] h-[60px]"
            style={{
              backgroundColor: `hsl(from ${colors.accentDark} h s l / 0.1)`,
            }}
          >
            <Image
              src="/coin.png"
              alt="Coins"
              className="h-full w-full object-cover object-center"
              draggable={false}
              width={60}
              height={60}
            />
          </div>

          <span
            data-testid="order-display-id"
            style={{ color: colors.primary }}
          >
            № {order.display_id}
          </span>
        </div>

        <span className="flex items-center" data-testid="order-created-at">
          {createdAt.toLocaleDateString("de-DE", {
            year: "numeric",
            month: "numeric",
            day: "numeric",
          })}
        </span>

        <span className="font-bold text-black/50">Delivered</span>

        <div
          className="flex gap-x-4 small:justify-end w-[300px] font-bold"
          style={{ color: colors.primary }}
        >
          <div className="flex items-center">
            <span className="px-2" data-testid="order-amount">
              {convertToLocale({
                amount: order.total,
                currency_code: order.currency_code,
              })}
            </span>
            <span className="font-normal text-black/20">l</span>
            <span className="px-2 mr-10">{`${numberOfLines} ${
              numberOfLines > 1 ? "items" : "item"
            }`}</span>

            <div
              className="p-5 cursor-pointer hover:opacity-40 transition">
              <svg
                width="17"
                height="10"
                viewBox="0 0 17 10"
                fill="none"
                xmlns="http://www.w3.org/2000/svg"
              >
                <path
                  d="M16.6621 0.350008C17.1127 0.816803 17.1125 1.57373 16.6621 2.04067L9.3161 9.64982C8.86533 10.1167 8.13467 10.1167 7.6839 9.64982L0.337902 2.04067C-0.11252 1.57373 -0.112749 0.816802 0.337902 0.350007C0.788555 -0.116788 1.5193 -0.116552 1.9701 0.350007L8.5 7.11382L15.0299 0.350008C15.4807 -0.116551 16.2114 -0.116787 16.6621 0.350008Z"
                  fill="#05295E"
                />
              </svg>
            </div>
          </div>
        </div>
      </div>
    </>
  )
}

export default OrderCard
