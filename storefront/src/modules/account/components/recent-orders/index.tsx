"use client"

import OrderCard from "@/modules/account/components/order-card"
import { HttpTypes } from "@medusajs/types"
import { useTheme } from "@/lib/context/theme-context"

type RecentOrdersProps = {
  orders: HttpTypes.StoreOrder[] | null
}

const RecentOrders = ({ orders }: RecentOrdersProps) => {
  const { colors } = useTheme();

  return (
    <div data-testid="overview-page-wrapper">
      <div className="hidden small:block">
        <div className="flex flex-col gap py-[30px]">
          <div className="flex flex-col gap-y-8 h-full col-span-1 row-span-2 flex-1">

            <div className="flex flex-col gap-y-4">
              <div className="flex items-center gap-x-2">
                <h2 className="text-[32px] leading-[44px] font-bold" style={{ color: colors.primary }}>
                  Recent orders
                </h2>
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
