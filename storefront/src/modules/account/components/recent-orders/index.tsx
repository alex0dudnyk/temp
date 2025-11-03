"use client"

import { useState } from "react"
import OrderCard from "@/modules/account/components/order-card"
import { HttpTypes } from "@medusajs/types"
import { useTheme } from "@/lib/context/theme-context"
import { useTranslation } from "@/hooks/use-translation"

type RecentOrdersProps = {
  orders: HttpTypes.StoreOrder[] | null
}

const RecentOrders = ({ orders }: RecentOrdersProps) => {
  const { colors } = useTheme()
  const { t } = useTranslation()

  const [selectedCategory, setSelectedCategory] = useState<Category>("All")

  const categories = [
    t('all'),
    t('fulfilment'),
    t('started'),
    t('completed'),
    t('disputed'),
  ] as const
  type Category = (typeof categories)[number]

  return (
    <div data-testid="overview-page-wrapper">
      <div className="hidden small:block">
        <div className="flex flex-col gap-y-[10px] h-full py-[30px]">
          <h2 className="text-[32px] leading-[44px] font-bold mb-5" style={{ color: colors?.primary }}>
            {t("recentOrders")}
          </h2>

          {/* Category switch (UI only) */}
          <div className="mb-4">
            <div className="flex gap-x-5" data-testid="order-category-switch">
              {categories.map((cat) => {
                const isSelected = cat === selectedCategory
                return (
                  <button key={cat} type="button"
                    data-testid={`category-btn-${cat}`}
                    onClick={() => setSelectedCategory(cat)}
                    className={`px-10 py-4 rounded-[20px] border font-medium transition ${!isSelected && 'hover:opacity-50'}`}
                    style={{
                      borderColor: isSelected ? colors?.accentDimmed : "rgba(0, 0, 0, 0.1)",
                      color: isSelected ? colors?.primary : `hsl(from ${colors.primary} / 60%)`,
                      backgroundColor: isSelected ? colors?.accent : colors.header,
                    }}
                  >
                    {cat}
                  </button>
                )
              })}
            </div>
          </div>

          <div className="flex flex-col gap-y-2" data-testid="orders-wrapper">
            {orders && orders.length > 0 ? (
              orders
                .slice(0, 5)
                .map((order) => <OrderCard order={order} key={order.id} />)
            ) : (
              <span data-testid="no-orders-message">{t('noRecentOrders')}</span>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

export default RecentOrders
