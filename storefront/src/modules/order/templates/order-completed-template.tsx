"use client"

import { useTheme } from "@/lib/context/theme-context"
import CheckoutTotals from "@/modules/checkout/components/checkout-totals"
import Items from "@/modules/order/components/items"
import { B2BOrder } from "@/types"
import { Heading } from "@medusajs/ui"

type OrderCompletedTemplateProps = {
  order: B2BOrder & { cart: { metadata: { account_login: string } } }
}

export default function OrderCompletedTemplate({
  order,
}: OrderCompletedTemplateProps) {
  const { colors } = useTheme()

  const paymentData = order.payment_collections?.[0].payments?.[0]?.provider_id
  const paymentMethod = paymentData ? paymentData?.split("_")?.[1] : ""
  const accountName = order?.cart?.metadata?.["account_login"]

  return (
    <>
      <div className="min-h-[calc(100vh-94px)] flex flex-col items-center px-4 pt-[230px] page-background">
        {/* Order header */}
        <div className="max-w-[1300px] w-full flex flex-col gap-6 bg-transparent">
          <Heading
            level="h1"
            className="flex items-center gap-x-[10px] w-full flex-1"
          >
            <svg
              width="52"
              height="52"
              viewBox="0 0 52 52"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <rect
                x="1"
                y="1"
                width="50"
                height="50"
                rx="25"
                stroke="#00D05D"
                strokeWidth="2"
              />
              <path
                d="M16 25.729L21.628 31.357C21.826 31.5576 22.0618 31.7168 22.3218 31.8255C22.5818 31.9343 22.8608 31.9902 23.1427 31.9902C23.4245 31.9902 23.7035 31.9343 23.9635 31.8255C24.2235 31.7168 24.4594 31.5576 24.6573 31.357L36 20.0156"
                stroke="#00D05D"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
              />
            </svg>

            <div>
              <span
                className="text-sm opacity-50"
                style={{ color: colors.text }}
              >
                #{order.display_id}
              </span>
              <h1
                className="text-2xl font-bold"
                style={{ color: colors.primary }}
              >
                Thank you!
              </h1>
            </div>
          </Heading>

          <div className="flex flex-col md:flex-row gap-5">
            {/* Left section */}
            <div
              className="flex-1 border rounded-[20px] p-[30px] h-[fit-content]"
              style={{
                backgroundColor: colors.cardBg,
                borderColor: colors.cardBorder,
              }}
            >
              <h2
                className="text-xl font-bold mb-5"
                style={{ color: colors.primary }}
              >
                Your order is confirmed
              </h2>
              <p className="text-base mb-5" style={{ color: colors.text }}>
                You’ll receive a confirmation email with your order number
                shortly.
              </p>

              <hr
                className="opacity-10 mb-5"
                style={{ borderColor: colors.text }}
              />

              <h2
                className="text-xl font-bold mb-5"
                style={{ color: colors.primary }}
              >
                Order Details
              </h2>

              <div className="grid grid-cols-2 items-start gap-x-10">
                <table>
                  <tbody>
                    <tr>
                      <td
                        className="pr-4 opacity-70"
                        style={{ color: colors.text }}
                      >
                        Contact information:
                      </td>
                      <td style={{ color: colors.text }}>{order.email}</td>
                    </tr>
                    {accountName && (
                      <tr>
                        <td
                          className="pr-4 pt-5 opacity-70"
                          style={{ color: colors.text }}
                        >
                          Player Name:
                        </td>
                        <td className="pt-5" style={{ color: colors.text }}>
                          {accountName}
                        </td>
                      </tr>
                    )}
                    <tr>
                      <td colSpan={2} className="pt-5">
                        <hr
                          className="opacity-10"
                          style={{ borderColor: colors.text }}
                        />
                      </td>
                    </tr>
                    <tr>
                      <td
                        className="pr-4 pt-5 opacity-70"
                        style={{ color: colors.text }}
                      >
                        Delivery Methods:
                      </td>
                      <td className="pt-5" style={{ color: colors.text }}>
                        Comfort trade
                      </td>
                    </tr>
                    <tr>
                      <td
                        className="pr-4 pt-5 opacity-70"
                        style={{ color: colors.text }}
                      >
                        Delivery Speed:
                      </td>
                      <td className="pt-5" style={{ color: colors.text }}>
                        1 h
                      </td>
                    </tr>
                  </tbody>
                </table>

                <table>
                  <tbody>
                    <tr>
                      <td
                        className="pr-4 opacity-70"
                        style={{ color: colors.text }}
                      >
                        Payment methods:
                      </td>
                      <td
                        style={{
                          color: colors.text,
                          textTransform: "capitalize",
                        }}
                      >
                        {paymentMethod}
                      </td>
                    </tr>
                  </tbody>
                </table>
              </div>

              {/*<ShippingDetails order={order} />*/}

              {/*<PaymentDetails order={order} />*/}

              {/*<ShippingDetails order={order} />*/}

              {/*<OrderDetails order={order} />*/}
            </div>

            {/* Right section (Summary) */}
            <div className="w-full h-[fit-content] md:w-80 rounded-xl p-6 flex gap-3 flex-col justify-between bg-[rgba(241,_250,_247,_1)]">
              <Items items={order.items} order={order} />

              <div className="space-y-2 text-sm text-gray-600 border-t pt-3">
                <CheckoutTotals cartOrOrder={order} />
              </div>
            </div>
          </div>
        </div>
      </div>
    </>
  )
}

// prev component
{
  /*<div className="py-6 min-h-[calc(100vh)]">
              <div className="content-container flex flex-col justify-center items-center gap-y-10 max-w-4xl h-full w-full">
                <div
                  className="flex flex-col gap-4 max-w-4xl h-full bg-white w-full py-10 order-completed-container"
                  data-testid="order-complete-container"
                >

                  <OrderDetails order={order} />
                  <Heading level="h2" className="flex flex-row text-3xl-regular">
                    Summary
                  </Heading>
                  <Items items={order.items} order={order} />
                  <CheckoutTotals cartOrOrder={order} />
                  <ShippingDetails order={order} />
                  <PaymentDetails order={order} />
                  <Help />
                </div>
              </div>
            </div>*/
}
