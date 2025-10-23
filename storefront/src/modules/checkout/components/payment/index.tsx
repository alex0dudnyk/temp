"use client"

import { useTranslation } from "@/hooks/use-translation"
import {
  isPaytabs,
  isStripe as isStripeFunc,
  paymentInfoMap,
} from "@/lib/constants"
import { initiatePaymentSession } from "@/lib/data/cart"
import PaymentContainer from "@/modules/checkout/components/payment-container"
import { StripeContext } from "@/modules/checkout/components/payment-wrapper"
import { ApprovalStatusType } from "@/types"
import { RadioGroup } from "@headlessui/react"
import { CheckCircleSolid, ExclamationCircle } from "@medusajs/icons"
import { Container, Heading, Text } from "@medusajs/ui"
import { PaymentElement } from "@stripe/react-stripe-js"
import { StripePaymentElementOptions } from "@stripe/stripe-js"
import { usePathname, useRouter, useSearchParams } from "next/navigation"
import { useCallback, useContext, useEffect, useMemo, useState } from "react"

const Payment = ({
  cart,
  availablePaymentMethods,
}: {
  cart: any
  availablePaymentMethods: any[]
}) => {
  const { t } = useTranslation()
  const activeSession = cart.payment_collection?.payment_sessions?.find(
    (paymentSession: any) => paymentSession.status === "pending"
  )

  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [stripeComplete, setStripeComplete] = useState(false)
  const [selectedPaymentMethod, setSelectedPaymentMethod] = useState(
    activeSession?.provider_id ?? ""
  )

  const [paytabsRedirectUrl, setPaytabsRedirectUrl] = useState<string | null>(
    null
  )

  const handlePaymentMethodChange = async (value: string) => {
    setSelectedPaymentMethod(value)
    setError(null)

    // Ініціалізація Paytabs одразу при виборі методу
    if (isPaytabs(value)) {
      setIsLoading(true)
      try {
        const { payment_collection } = await initiatePaymentSession(cart, {
          provider_id: value,
          data: {
            cart_id: cart.id,
          },
        })

        const paymentSession =
          payment_collection?.payment_sessions?.[
            payment_collection.payment_sessions.length - 1
          ]

        const redirect_url = paymentSession?.data?.redirect_url

        if (typeof redirect_url === "string") {
          setPaytabsRedirectUrl(redirect_url)
        }
      } catch (err: any) {
        setError(err.message)
      } finally {
        setIsLoading(false)
      }
    }
  }

  useEffect(() => {
    if (!activeSession?.provider_id && availablePaymentMethods?.[0]?.id) {
      handlePaymentMethodChange(availablePaymentMethods[0].id)
    }
  }, [])

  const searchParams = useSearchParams()
  const router = useRouter()
  const pathname = usePathname()

  const requiresApproval =
    cart.company?.approval_settings?.requires_admin_approval ||
    cart.company?.approval_settings?.requires_sales_manager_approval

  const cartApprovalStatus = cart.approval_status?.status
  const customerIsAdmin = cart.customer?.employee?.is_admin || false

  const stripeReady = useContext(StripeContext)

  const paidByGiftcard =
    cart?.gift_cards && cart?.gift_cards?.length > 0 && cart?.total === 0

  const useOptions: StripePaymentElementOptions = useMemo(() => {
    return {
      layout: "tabs",
    }
  }, [])

  const createQueryString = useCallback(
    (name: string, value: string) => {
      const params = new URLSearchParams(searchParams)
      params.set(name, value)

      return params.toString()
    },
    [searchParams]
  )

  const validateCheckout = (): string | null => {
    // Перевірка методу доставки
    if (!cart.shipping_methods || cart.shipping_methods.length === 0) {
      return "Please select a delivery method"
    }

    // Перевірка контактних даних
    if (!cart.email) {
      return "Please provide your email"
    }

    // if (!cart.shipping_address?.address_1) {
    //   return "Please provide shipping address"
    // }

    // if (!cart.billing_address?.address_1) {
    //   return "Please provide billing address"
    // }

    // Перевірка методу оплати
    if (!paidByGiftcard && !selectedPaymentMethod) {
      return "Please select a payment method"
    }

    return null
  }

  const handleSubmit = async () => {
    setIsLoading(true)
    setError(null)

    const validationError = validateCheckout()
    if (validationError) {
      setError(validationError)
      setIsLoading(false)
      return
    }

    try {
      if (isPaytabs(selectedPaymentMethod)) {
        if (paytabsRedirectUrl) {
          window.location.href = paytabsRedirectUrl
        } else {
          setError("Payment session not initialized")
        }
      } else {
        const shouldInputCard =
          isStripeFunc(selectedPaymentMethod) && !activeSession

        if (
          !activeSession ||
          activeSession.provider_id !== selectedPaymentMethod
        ) {
          await initiatePaymentSession(cart, {
            provider_id: selectedPaymentMethod,
          })
        }

        if (!shouldInputCard) {
          const step =
            requiresApproval &&
            (!customerIsAdmin ||
              cartApprovalStatus !== ApprovalStatusType.APPROVED)
              ? "review"
              : "review"

          return router.push(pathname + "?" + createQueryString("step", step), {
            scroll: false,
          })
        }
      }
    } catch (err: any) {
      setError(err.message)
    } finally {
      setIsLoading(false)
    }
  }

  const isComplete = paidByGiftcard || !!selectedPaymentMethod

  return (
    <div>
      <div className="flex flex-col mb-[20px]">
        <Heading
          level="h2"
          className="flex flex-row text-xl gap-x-2 items-center font-bold"
        >
          Payment Method
          {isComplete ? (
            <CheckCircleSolid className="text-green-500" />
          ) : (
            <ExclamationCircle className="text-orange-500" />
          )}
        </Heading>
      </div>
      <Container className="theme-card rounded-[20px]">
        <div className="ml-[3px] mb-[12px]">
          <span className="grey-text font-size-[14px]">
            Choose payment method
          </span>
        </div>
        {!paidByGiftcard && availablePaymentMethods?.length && (
          <>
            <RadioGroup
              value={selectedPaymentMethod}
              onChange={(value: string) => handlePaymentMethodChange(value)}
            >
              {availablePaymentMethods
                .sort((a, b) => {
                  return a.provider_id > b.provider_id ? 1 : -1
                })
                .map((paymentMethod, index) => {
                  return (
                    <PaymentContainer
                      paymentInfoMap={paymentInfoMap}
                      paymentProviderId={paymentMethod.id}
                      key={paymentMethod.id}
                      selectedPaymentOptionId={selectedPaymentMethod}
                      isLast={index === availablePaymentMethods.length - 1}
                    />
                  )
                })}
            </RadioGroup>
            {stripeReady && selectedPaymentMethod === "pp_stripe_stripe" && (
              <div className="mt-5 transition-all duration-150 ease-in-out">
                <Text className="txt-medium-plus text-ui-fg-base mb-1">
                  Enter your payment details:
                </Text>

                <PaymentElement
                  options={useOptions}
                  onChange={(e) => {
                    setStripeComplete(e.complete)
                  }}
                />
              </div>
            )}
          </>
        )}
        {/*
        {paidByGiftcard && (
          <div className="flex flex-col w-1/3">
            <Text
              className="txt-medium text-ui-fg-subtle"
              data-testid="payment-method-summary"
            >
              Gift card
            </Text>
          </div>
        )} */}

        {/* <div className="flex flex-col gap-y-2 items-end">
          <ErrorMessage
            error={error}
            data-testid="payment-method-error-message"
          />
          <Button
            size="large"
            className="mt-6"
            onClick={handleSubmit}
            isLoading={isLoading}
            disabled={
              (selectedPaymentMethod === "pp_stripe_stripe" &&
                activeSession &&
                !stripeComplete) ||
              (!selectedPaymentMethod && !paidByGiftcard)
            }
            data-testid="submit-payment-button"
          >
            {!selectedPaymentMethod && !paidByGiftcard
              ? t("selectPaymentMethod")
              : requiresApproval &&
                (!customerIsAdmin ||
                  cartApprovalStatus !== ApprovalStatusType.APPROVED)
              ? t("reviewOrder")
              : t("securePayment")}
          </Button>
        </div> */}
      </Container>
    </div>
  )
}

export default Payment
