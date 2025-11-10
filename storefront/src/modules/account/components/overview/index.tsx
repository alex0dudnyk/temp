"use client"

import { useTranslation } from "@/hooks/use-translation"
import PersonIcon from "@/icons/Person.svg"
import { useTheme } from "@/lib/context/theme-context"
import { B2BCustomer } from "@/types/global"
import { HttpTypes } from "@medusajs/types"

type OverviewProps = {
  customer: B2BCustomer | null
  region?: HttpTypes.StoreRegion | null
}

const Overview = ({ customer }: OverviewProps) => {
  const { colors } = useTheme()
  const { t } = useTranslation()

  return (
    <div data-testid="overview-page-wrapper">
      <div className="hidden small:flex gap-x-5 px-5">
        <div
          className="w-[90px] aspect-square rounded-full border-4 border-black/10 grid place-items-center"
          style={{ backgroundColor: colors.cardBg, color: colors.primary }}
        >
          <PersonIcon style={{ zoom: 1.25 }} />
        </div>

        <div>
          <h1
            className="text-2xl font-bold mb-[15px]"
            style={{ color: colors.primary }}
          >
            {customer?.first_name} {customer?.last_name}
          </h1>

          <div className="flex text-sm gap-x-10">
            {customer?.phone && (
              <div className="flex flex-col gap-y-[5px]">
                <span className="text-black/70 text-xs">
                  {t("mobileNumber")}
                </span>
                <span
                  data-testid="customer-phone"
                  data-value={customer?.phone}
                  style={{ color: colors.primary }}
                >
                  {customer?.phone}
                </span>
              </div>
            )}

            {customer?.email && (
              <div className="flex flex-col gap-y-[5px]">
                <span className="text-black/70 text-xs">{t("email")}</span>
                <span
                  data-testid="customer-email"
                  data-value={customer?.email}
                  style={{ color: colors.primary }}
                >
                  {customer?.email}
                </span>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

const getProfileCompletion = (customer: B2BCustomer | null) => {
  let count = 0

  if (!customer) {
    return 0
  }

  if (customer.email) {
    count++
  }

  if (customer.first_name && customer.last_name) {
    count++
  }

  if (customer.phone) {
    count++
  }

  const billingAddress = customer.addresses?.find(
    (addr) => addr.is_default_billing
  )

  if (billingAddress) {
    count++
  }

  return (count / 4) * 100
}

export default Overview
