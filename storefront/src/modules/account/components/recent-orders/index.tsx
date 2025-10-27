import OrderCard from "@/modules/account/components/order-card"
import { HttpTypes } from "@medusajs/types"
import { Heading } from "@medusajs/ui"

type RecentOrdersProps = {
  orders: HttpTypes.StoreOrder[] | null
}

const RecentOrders = ({ orders }: RecentOrdersProps) => {
  return (
    <div data-testid="overview-page-wrapper">
      <div className="hidden small:block">
        <div className="flex flex-col gap py-8">
          <div className="flex flex-col gap-y-8 h-full col-span-1 row-span-2 flex-1">

            <div className="flex flex-col gap-y-4">
              <div className="flex items-center gap-x-2">
                <Heading level="h3" className="text-xl text-neutral-950">
                  Recent orders
                </Heading>
              </div>
              <div
                className="flex flex-col gap-y-2"
                data-testid="orders-wrapper"
              >
                {orders && orders.length > 0 ? (
                  orders
                    .slice(0, 5)
                    .map((order) => <OrderCard order={order} key={order.id} />)
                ) : (
                  <span data-testid="no-orders-message">No recent orders</span>
                )}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default RecentOrders
