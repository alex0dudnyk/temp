"use client"

import User from "@/modules/common/icons/user"
import { B2BCustomer } from "@/types/global"
import ActiveNavLink from "@/modules/layout/components/active-nav-link"
import { useTranslation } from "@/lib/hooks/use-translation"

export default function AccountButton({
  customer,
}: {
  customer: B2BCustomer | null
}) {
  const { t } = useTranslation()
  
  return (
    <ActiveNavLink href="/account" className="account-button">
      <button className="account-button" data-testid="account-button">
        <User />
        <span>
          {customer ? customer.first_name : t('logIn')}
        </span>
      </button>
    </ActiveNavLink>
  )
}
