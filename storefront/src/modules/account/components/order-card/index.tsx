// src/modules/account/components/order-card/index.tsx
import { useTranslation } from "@/hooks/use-translation"
import { useLanguage } from "@/lib/context/language-context"
import { useTheme } from "@/lib/context/theme-context"
import { convertToLocale } from "@/lib/util/money"
import { removeCoinsAmountInTitle } from "@/lib/util/remove-coins-amount-in-title"
import { HttpTypes } from "@medusajs/types"
import Image from "next/image"
import { useMemo, useState } from "react"

type OrderCardProps = {
  order: HttpTypes.StoreOrder
}

const defaultColors = {
  primary: "#05295E",
  cardBg: "#ffffff",
  cardBorder: "#e5e7eb",
  accentDark: "#00d05d",
}

const OrderCard = ({ order }: OrderCardProps) => {
  const theme = useTheme()
  const colors = theme?.colors ?? defaultColors
  const { t } = useTranslation()
  const { isRTL } = useLanguage()

  const [expanded, setExpanded] = useState(false)

  const createdAt = new Date(order.created_at)
  const numberOfLines = useMemo(() => {
    return (
      order.items?.reduce((acc, item) => {
        return acc + item.quantity
      }, 0) ?? 0
    )
  }, [order])

  console.log("order", order)

  return (
    <>
      <div
        className="p-[15px] rounded-[20px] border"
        style={{
          backgroundColor: colors.cardBg,
          borderColor: colors.cardBorder,
        }}
      >
        <div className="flex small:flex-row flex-col small:justify-between small:items-center gap-y-2 items-start">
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
          <span className="font-bold text-black/50">{order.status}</span>

          <div
            className="flex gap-x-4 w-[300px] font-bold"
            style={{
              color: colors.primary,
              justifyContent: isRTL ? "justify-end" : "justify-start",
            }}
          >
            <div className="flex items-center">
              <span className="px-2" data-testid="order-amount">
                {convertToLocale({
                  amount: order.total,
                  currency_code: order.currency_code,
                })}
              </span>

              <div
                className="p-5 cursor-pointer hover:opacity-40 transition"
                onClick={() => setExpanded((v) => !v)}
                role="button"
                aria-expanded={expanded}
                aria-label={
                  expanded ? "Collapse order details" : "Expand order details"
                }
                data-testid="order-toggle-details"
              >
                <svg
                  width="17"
                  height="10"
                  viewBox="0 0 17 10"
                  fill="none"
                  xmlns="http://www.w3.org/2000/svg"
                  style={{
                    transform: expanded ? "rotate(180deg)" : "rotate(0deg)",
                    transition: "transform 160ms ease",
                  }}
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

        {/* Expanded details area */}
        <div
          className={`w-full transition-all duration-200 ${
            expanded ? "max-h-[900px] opacity-100" : "max-h-0 opacity-0"
          } overflow-hidden`}
          aria-hidden={!expanded}
        >
          <div className="m-5 pt-[30px] border-t border-black/10">
            <div className="flex flex-col gap-y-7 mb-5">
              {order.items?.length ? (
                order.items.map((item) => (
                  <div
                    key={item.id}
                    className="flex items-center justify-between gap-x-4"
                  >
                    <div className="flex items-center gap-x-3">
                      <div
                        className="rounded-[20px] w-[60px] h-[60px]"
                        style={{
                          backgroundColor: `hsl(from ${colors.accentDark} h s l / 0.1)`,
                        }}
                      >
                        <Image
                          src={item.thumbnail || "/coin.png"}
                          alt={item.title || "product"}
                          className="h-full w-full object-cover object-center"
                          draggable={false}
                          width={60}
                          height={60}
                        />
                      </div>
                      <div>
                        <div
                          className="text-2xl font-bold mb-1"
                          style={{ color: colors.primary }}
                        >
                          {removeCoinsAmountInTitle(
                            item.subtitle || item.variant?.title || "Product"
                          )}
                        </div>
                        <div className="text-sm text-black/70">
                          {item.title}
                        </div>
                      </div>
                    </div>

                    <div
                      className="flex items-center text-xl font-semibold gap-x-[10px]"
                      style={{ color: colors.primary }}
                    >
                      <span>
                        {convertToLocale({
                          amount:
                            // prefer item.unit_price or fall back to order total per item if needed
                            item.unit_price * item.quantity ||
                            Math.round(
                              (order.total || 0) / (numberOfLines || 1)
                            ),
                          currency_code: order.currency_code,
                        })}
                      </span>
                      <span className="font-normal text-black/20">l</span>
                      <span>{item.quantity}K</span>
                    </div>
                  </div>
                ))
              ) : (
                <div className="text-sm text-black/40">No items</div>
              )}
            </div>

            <div className="border-t border-black/10 grid grid-cols-[1fr_auto_1fr] gap-x-[35px] pt-5">
              <div>
                <h4
                  className="text-2xl font-bold mb-5"
                  style={{ color: colors.primary }}
                >
                  {t("delivery")}
                </h4>

                <div className="flex gap-x-6">
                  <div className="flex flex-col gap-y-[10px] text-black/50">
                    <span>{t("deliveryMethod")}:</span>
                    <span>{t("deliverySpeed")}:</span>
                    <span>{t("receiver")}:</span>
                  </div>

                  <div
                    className="flex flex-col font-bold gap-y-[10px]"
                    style={{ color: colors.primary }}
                  >
                    <span>Comfort Trade</span>
                    <span>1h</span>
                    <span>Lorem Ipsum</span>
                  </div>
                </div>
              </div>
              <div className="h-full border-r border-black/10" />
              <div className="">
                <h4
                  className="text-2xl font-bold mb-5"
                  style={{ color: colors.primary }}
                >
                  {t("payment")}
                </h4>

                <div className="flex gap-x-6">
                  <div className="flex flex-col gap-y-[10px] text-black/50">
                    <span>{t("paymentMethod")}:</span>
                    <span>{t("amount")}</span>
                    <span>{t("deliveryCost")}:</span>
                  </div>

                  <div
                    className="flex flex-col font-bold gap-y-[10px]"
                    style={{ color: colors.primary }}
                  >
                    <span>PayTabs</span>
                    <span>
                      {convertToLocale({
                        amount: order.total,
                        currency_code: order.currency_code,
                      })}
                    </span>
                    <span>0 $</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </>
  )
}

export default OrderCard
