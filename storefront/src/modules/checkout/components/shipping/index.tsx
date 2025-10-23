"use client"

import { setShippingMethod } from "@/lib/data/cart"
import { convertToLocale } from "@/lib/util/money"
import ErrorMessage from "@/modules/checkout/components/error-message"
import Divider from "@/modules/common/components/divider"
import Radio from "@/modules/common/components/radio"
import { B2BCart } from "@/types"
import { RadioGroup, Radio as RadioGroupOption } from "@headlessui/react"
import { CheckCircleSolid, ExclamationCircle } from "@medusajs/icons"
import { HttpTypes } from "@medusajs/types"
import { Container, Heading, clx } from "@medusajs/ui"
import { useEffect, useState } from "react"

type ShippingProps = {
  cart: B2BCart
  availableShippingMethods: HttpTypes.StoreCartShippingOption[] | null
}

const Shipping: React.FC<ShippingProps> = ({
  cart,
  availableShippingMethods,
}) => {
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const selectedShippingMethod = availableShippingMethods?.find(
    (method) => method.id === cart.shipping_methods?.at(-1)?.shipping_option_id
  )

  const selectedMethodId = selectedShippingMethod?.id || ""
  const isComplete = cart.shipping_methods && cart.shipping_methods.length > 0

  const set = async (id: string) => {
    setIsLoading(true)
    setError(null)
    await setShippingMethod({ cartId: cart.id, shippingMethodId: id })
      .catch((err) => {
        setError(err.message)
      })
      .finally(() => {
        setIsLoading(false)
      })
  }

  useEffect(() => {
    if (!selectedShippingMethod) {
      set(availableShippingMethods?.[0]?.id || "")
    }
  }, [])

  return (
    <div>
      <div className="flex flex-col mb-[20px]">
        <Heading
          level="h2"
          className="flex flex-row text-xl gap-x-2 items-center font-bold"
        >
          Delivery
          {isComplete ? (
            <CheckCircleSolid className="text-green-500" />
          ) : (
            <ExclamationCircle className="text-orange-500" />
          )}
        </Heading>
      </div>
      <Container
        className="theme-card rounded-[20px]"
        data-testid="delivery-options-container"
      >
        <div className="ml-[3px] mb-[12px]">
          <span className="grey-text font-size-[14px]">
            Choose delivery method
          </span>
        </div>
        <RadioGroup value={selectedMethodId} onChange={set}>
          {availableShippingMethods?.map((option, index) => (
            <div key={option.id}>
              <RadioGroupOption
                value={option.id}
                data-testid="delivery-option-radio"
                className={clx(
                  "flex items-center justify-between text-small-regular cursor-pointer py-2",
                  {
                    "border-ui-border-interactive":
                      option.id === selectedShippingMethod?.id,
                  }
                )}
                disabled={isLoading}
              >
                <div className="flex items-center gap-x-4">
                  <Radio checked={option.id === selectedShippingMethod?.id} />
                  <span className="text-base-regular">{option.name}</span>
                </div>
                <span className="justify-self-end text-ui-fg-base">
                  {convertToLocale({
                    amount: option.amount!,
                    currency_code: cart?.currency_code,
                  })}
                </span>
              </RadioGroupOption>
              {index !== availableShippingMethods.length - 1 && <Divider />}
            </div>
          ))}
        </RadioGroup>
        <ErrorMessage
          error={error}
          data-testid="delivery-option-error-message"
        />
      </Container>
    </div>
  )
}

export default Shipping
