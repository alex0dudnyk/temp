"use client"

import { useTranslation } from "@/hooks/use-translation"
import { isPaytabs } from "@/lib/constants"
import { initiatePaymentSession } from "@/lib/data/cart"
import { checkSpendingLimit } from "@/lib/util/check-spending-limit"
import ErrorMessage from "@/modules/checkout/components/error-message"
import PaymentButton from "@/modules/checkout/components/payment-button"
import Button from "@/modules/common/components/button"
import CustomCheckbox from "@/modules/common/components/checkbox"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import { B2BCart, B2BCustomer } from "@/types"
import { ExclamationCircle } from "@medusajs/icons"
import { useEffect, useState } from "react"

const Review = ({
  cart,
  customer,
}: {
  cart: B2BCart
  customer: B2BCustomer | null
}) => {
  const spendLimitExceeded = customer
    ? checkSpendingLimit(cart, customer)
    : false

  const paymentSession = cart.payment_collection?.payment_sessions?.[0]
  const isPaytabsSelected = isPaytabs(paymentSession?.provider_id)

  const [isCheckboxChecked, setIsCheckboxChecked] = useState(false)
  const [checkboxInvalid, setCheckboxInvalid] = useState(false)

  useEffect(() => {
    const onValidate = () => {
      setCheckboxInvalid(!isCheckboxChecked)
    }
    window.addEventListener("checkout:validate", onValidate)
    return () => window.removeEventListener("checkout:validate", onValidate)
  }, [isCheckboxChecked])

  return (
    <>
      <div className="flex flex-col gap-y-2">
        {spendLimitExceeded ? (
          <>
            <div className="flex items-center gap-x-2 bg-gray-600/30 p-3 rounded-md shadow-borders-base">
              <ExclamationCircle className="text-orange-500 w-fit overflow-visible" />
              <p className="text-white text-xs">
                This order exceeds your spending limit.
                <br />
                Please contact your manager for approval.
              </p>
            </div>
            <Button className="w-full h-10 rounded-full shadow-none" disabled>
              Place Order
            </Button>
          </>
        ) : isPaytabsSelected ? (
          <PaytabsReviewButton agree={isCheckboxChecked} cart={cart} />
        ) : (
          <PaymentButton cart={cart} data-testid="submit-order-button" />
        )}
      </div>
      <div className="flex items-start gap-x-1 w-full">
        <div className="min-w-5 mr-[10px]">
          <CustomCheckbox
            name="accept-terms-checkbox"
            dataTestId="accept-terms-checkbox"
            checked={isCheckboxChecked}
            onChange={() => {
              const next = !isCheckboxChecked
              setIsCheckboxChecked(next)
              if (next) setCheckboxInvalid(false)
            }}
            invalid={checkboxInvalid}
          />
        </div>
        <p className="text-gray-400 mb-1">
          By Completing this order, I agree to Gaming coins{" "}
          <LocalizedClientLink
            href="/terms-of-sale"
            className="hover:text-blue-300 font-bold"
            target="_blank"
          >
            Terms of Sale
          </LocalizedClientLink>{" "}
          and{" "}
          <LocalizedClientLink
            href="/privacy-policy"
            className="hover:text-blue-300 font-bold"
            target="_blank"
          >
            Privacy Policy
          </LocalizedClientLink>
        </p>
      </div>
    </>
  )
}

const PaytabsReviewButton = ({
  cart,
  agree,
}: {
  cart: B2BCart
  agree: boolean
}) => {
  const { t } = useTranslation()
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const handlePaytabs = async () => {
    // завжди активна кнопка, але якщо не валідно — тільки підсвічуємо
    window.dispatchEvent(new Event("checkout:validate"))

    const notReady =
      !cart.email ||
      (cart.shipping_methods?.length ?? 0) < 1 ||
      !cart?.metadata?.account_login ||
      !cart?.metadata?.account_password ||
      !cart?.metadata?.backup_code_1 ||
      !cart?.metadata?.backup_code_2 ||
      !cart?.metadata?.backup_code_3

    if (!agree || notReady) {
      return
    }

    setSubmitting(true)
    setError(null)
    try {
      const existing = cart.payment_collection?.payment_sessions?.find(
        (s) => s.status === "pending" && isPaytabs(s.provider_id)
      )

      let redirectUrl = (existing as any)?.data?.redirect_url as
        | string
        | undefined
      let providerId = existing?.provider_id

      if (!redirectUrl) {
        if (!providerId) {
          providerId = cart.payment_collection?.payment_sessions?.find((s) =>
            isPaytabs(s.provider_id)
          )?.provider_id
        }

        if (providerId) {
          const { payment_collection } = await initiatePaymentSession(cart, {
            provider_id: providerId,
            data: { cart_id: cart.id },
          })
          const newSession =
            payment_collection?.payment_sessions?.[
              payment_collection.payment_sessions.length - 1
            ]
          redirectUrl = (newSession as any)?.data?.redirect_url as
            | string
            | undefined
        }
      }

      if (typeof redirectUrl === "string") {
        window.location.href = redirectUrl
        return
      }

      setError("Payment session not initialized")
    } catch (e: any) {
      setError(e.message)
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <>
      <Button
        className="w-full h-10 rounded-full shadow-none"
        isLoading={submitting}
        onClick={handlePaytabs}
        data-testid="submit-order-button"
      >
        {t("Secure Payment")}
      </Button>
      <ErrorMessage error={error} data-testid="paytabs-review-error" />
    </>
  )
}

export default Review
