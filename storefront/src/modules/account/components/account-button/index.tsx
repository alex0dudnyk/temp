"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useCookieConsent } from "@/lib/context/cookie-context"
import User from "@/modules/common/icons/user"
import ActiveNavLink from "@/modules/layout/components/active-nav-link"
import { B2BCustomer } from "@/types/global"
import { useMemo } from "react"

export default function AccountButton({
  customer,
}: {
  customer: B2BCustomer | null
}) {
  const { t } = useTranslation()
  const { consent, hasUserConsentForCategories, showPreferencesPopup } =
    useCookieConsent()

  // Evaluate consent once per render
  const consentGiven = useMemo(() => {
    return hasUserConsentForCategories(["necessary"], [])
  }, [consent])

  console.log("login button in header, customer:", customer)

  const content = (
    <>
      <User />
      <span>{customer ? customer.first_name : t("logIn")}</span>
    </>
  )

  return consentGiven ? (
    <ActiveNavLink
      href="/account"
      className="account-button flex gap-[10px] items-center text-xl"
      data-testid="account-button"
    >
      {content}
    </ActiveNavLink>
  ) : (
    <span
      onClick={showPreferencesPopup}
      className="account-button flex gap-[10px] items-center text-xl cursor-pointer"
      data-testid="account-button"
    >
      {content}
    </span>
  )
}
