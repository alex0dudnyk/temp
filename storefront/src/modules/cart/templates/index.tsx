// src/modules/cart/templates/index.tsx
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
  const searchParams = useSearchParams()
  const [shownPaymentError, setShownPaymentError] = useState(false)
  const [showPaymentModal, setShowPaymentModal] = useState(false)

  useEffect(() => {
    const error = searchParams?.get("error")
    if (error === "payment_failed" && !shownPaymentError) {
      setShowPaymentModal(true)
      setShownPaymentError(true)
      // leave removal to close handler so user sees the modal even if removal is delayed
    }
  }, [searchParams, shownPaymentError])

  const handleClose = () => {
    setShowPaymentModal(false)
    if (typeof window !== "undefined") {
      const cleanPath = window.location.pathname
      window.history.replaceState({}, "", cleanPath)
    }
  }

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

      {showPaymentModal && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center"
          role="dialog"
          aria-modal="true"
        >
          <div className="absolute inset-0 bg-black/40" onClick={handleClose} />
          <div className="relative bg-[white] rounded-lg max-w-md w-full p-6 mx-4 shadow-lg">
            <h3 className="text-lg font-semibold mb-2">Payment Failed</h3>
            <p className="text-sm text-gray-700 mb-4">
              Your payment could not be processed. Please try again or contact
              support.
            </p>
            <div className="flex justify-end">
              <button
                onClick={handleClose}
                className="px-4 py-2 bg-primary text-white rounded hover:opacity-50 transition"
                data-testid="payment-error-close"
              >
                OK
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

export default CartTemplate
