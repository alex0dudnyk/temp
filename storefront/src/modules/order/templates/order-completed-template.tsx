import { Heading } from "@medusajs/ui"
import CheckoutTotals from "@/modules/checkout/components/checkout-totals"
//import Help from "@/modules/order/components/help"
import Items from "@/modules/order/components/items"
import OrderDetails from "@/modules/order/components/order-details"
import PaymentDetails from "@/modules/order/components/payment-details"
import ShippingDetails from "@/modules/order/components/shipping-details"
import { B2BOrder } from "@/types"

type OrderCompletedTemplateProps = {
  order: B2BOrder
}

export default async function OrderCompletedTemplate({
  order,
}: OrderCompletedTemplateProps) {
  return (
    <>
      <div className="min-h-screen from-blue-50 to-white flex flex-col items-center justify-center px-4 py-10 page-background">
        {/* Order header */}
        <div className="max-w-[1300px] w-full flex flex-col gap-6 bg-transparent">
          <Heading
            level="h1"
            className="flex flex-col gap-y-3 text-ui-fg-base text-3xl w-full flex-1 px-2"
          >
            <span className="text-sm text-gray-700">
              Order - #{order.display_id}
            </span>
            <span className="text-xl font-semibold text-gray-800">
              Thank you!
            </span>
          </Heading>

          <div className="flex flex-col md:flex-row gap-5">
            {/* Left section */}
            <div className="flex-1 border border-blue-100 rounded-xl p-6 bg-[rgba(241,_250,_247,_1)]">
              <h2 className="text-lg font-semibold text-gray-800 mb-1">
                Your order is confirmed
              </h2>
              <p className="text-sm text-gray-500 mb-6">
                You’ll receive a confirmation email with your order number
                shortly.
              </p>

              <ShippingDetails order={order} />

              <PaymentDetails order={order} />

              <ShippingDetails order={order} />

              <OrderDetails order={order} />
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
