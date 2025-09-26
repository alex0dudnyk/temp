"use client"

import User from "@/modules/common/icons/user"
import { HttpTypes } from "@medusajs/types"
import ActiveNavLink from "@/modules/layout/components/active-nav-link"
import { useTranslation } from "@/lib/hooks/use-translation"

export default function AccountButton({
  customer,
}: {
  customer: HttpTypes.StoreCustomer | null
}) {
  const { t } = useTranslation()
  
  return (
    <ActiveNavLink href="/account" className="account-button">
      <button className="account-button" data-testid="account-button">
        <User />
        <span>
          {customer ? customer.first_name : t('login')}
        </span>
      </button>
    </ActiveNavLink>
  )
}
