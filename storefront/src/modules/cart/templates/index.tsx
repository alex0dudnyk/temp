"use client"

import { useCart } from "@/lib/context/cart-context"
import { checkSpendingLimit } from "@/lib/util/check-spending-limit"
import ApprovalStatusBanner from "@/modules/cart/components/approval-status-banner"
import EmptyCartMessage from "@/modules/cart/components/empty-cart-message"
import ItemsTemplate from "@/modules/cart/templates/items"
import Summary from "@/modules/cart/templates/summary"
import { B2BCustomer } from "@/types/global"
import { Heading } from "@medusajs/ui"
import { useMemo, useEffect, useState } from "react"
import { useSearchParams } from "next/navigation"

const CartTemplate = ({ customer }: { customer: B2BCustomer | null }) => {
  const { cart } = useCart()
  const searchParams = useSearchParams();
  const [shownPaymentError, setShownPaymentError] = useState(false);

  useEffect(() => {
    const error = searchParams?.get("error")
    if (error === "payment_failed" && !shownPaymentError) {
      // simple pop-up
      alert(
        "Payment failed. Your payment could not be processed. Please try again or contact support."
      )
      setShownPaymentError(true)
      // remove query so the popup doesn't show again on reload/navigation
      if (typeof window !== "undefined") {
        window.history.replaceState({}, "", window.location.pathname)
      }
    }
  }, [searchParams, shownPaymentError])

  const spendLimitExceeded = useMemo(
    () => checkSpendingLimit(cart, customer),
    [cart, customer]
  )

  const totalItems = useMemo(
    () => cart?.items?.reduce((acc, item) => acc + item.quantity, 0) || 0,
    [cart?.items]
  )

  return (
    <div className="min-h-[100vh] pt-[160px] page-background">
      <div
        className="content-container !bg-transparent max-w-full flex justify-center items-center"
        data-testid="cart-container"
      >
        {cart?.items && (
          <div className="flex flex-col py-6 gap-y-[20px] bg-transparent max-w-[1300px] flex-1">
            <Heading className="bg-transparent text-[rgba(5,_41,_94,_1)] font-bold text-[20px] leading-[100%] tracking-[0%]">
              Product information
            </Heading>

            <div className="grid grid-cols-1 small:grid-cols-[1fr_360px] gap-[20px] !bg-transparent">
              <div className="flex flex-col gap-y-2">
                {cart?.approvals && cart.approvals.length > 0 && (
                  <ApprovalStatusBanner cart={cart} />
                )}
                <ItemsTemplate cart={cart} />
              </div>

              <div className="relative bg-transparent">
                <div className="flex flex-col gap-y-8 sticky top-20">
                  {cart && cart.region && (
                    <Summary
                      customer={customer}
                      spendLimitExceeded={spendLimitExceeded}
                    />
                  )}
                </div>
              </div>
            </div>
          </div>
        )}

        {!cart?.items && <EmptyCartMessage />}
      </div>
    </div>
  )
}

export default CartTemplate
