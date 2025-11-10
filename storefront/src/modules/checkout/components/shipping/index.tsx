"use client"

import { setShippingMethod } from "@/lib/data/cart"
import { convertToLocale } from "@/lib/util/money"
import ErrorMessage from "@/modules/checkout/components/error-message"
import Divider from "@/modules/common/components/divider"
import Radio from "@/modules/common/components/radio"
import { B2BCart } from "@/types"
import { RadioGroup, Radio as RadioGroupOption } from "@headlessui/react"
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
  const [invalid, setInvalid] = useState(false)

  const selectedShippingMethod = availableShippingMethods?.find(
    (method) => method.id === cart.shipping_methods?.at(-1)?.shipping_option_id
  )

  const selectedMethodId = selectedShippingMethod?.id || ""

  const set = async (id: string) => {
    setIsLoading(true)
    setError(null)
    setInvalid(false)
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
    const onValidate = () => {
      const hasMethod = Boolean(
        cart.shipping_methods && cart.shipping_methods.length > 0
      )
      setInvalid(!hasMethod)
    }
    window.addEventListener("checkout:validate", onValidate)
    return () => window.removeEventListener("checkout:validate", onValidate)
  }, [cart.shipping_methods])

  return (
    <div>
      <div className="flex flex-col mb-[20px]">
        <Heading
          level="h2"
          className="flex flex-row text-xl gap-x-2 items-center font-bold"
        >
          Delivery Method
        </Heading>
      </div>
      <Container
        data-testid="delivery-options-container"
        className={
          "theme-card rounded-[20px] " +
          clx({
            "ring-1 ring-red-500": invalid,
          })
        }
      >
        {/* <div className="ml-[3px] mb-[12px]">
          <span className="grey-text font-size-[14px]">
            Choose delivery method
          </span>
        </div> */}
        <div>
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
                {index < availableShippingMethods.length - 1 && <Divider />}
              </div>
            ))}
          </RadioGroup>
        </div>
        <ErrorMessage
          error={error}
          data-testid="delivery-option-error-message"
        />
      </Container>
    </div>
  )
}

export default Shipping
