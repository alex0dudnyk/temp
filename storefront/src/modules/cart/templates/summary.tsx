"use client"

import { useCart } from "@/lib/context/cart-context"
import { getCheckoutStep } from "@/lib/util/get-checkout-step"
import CartTotals from "@/modules/cart/components/cart-totals"
import Button from "@/modules/common/components/button"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import { B2BCustomer } from "@/types"
import { ApprovalStatusType } from "@/types/approval"
import { ExclamationCircle } from "@medusajs/icons"
import {Container, Divider} from "@medusajs/ui"
import { useTranslation } from "@/hooks/use-translation"

type SummaryProps = {
  customer: B2BCustomer | null
  spendLimitExceeded: boolean
}

const Summary = ({ customer, spendLimitExceeded }: SummaryProps) => {
  const { t } = useTranslation()
  const { handleEmptyCart, cart } = useCart()

  if (!cart) return null

  const checkoutStep = getCheckoutStep(cart)
  const checkoutPath = checkoutStep
    ? `/checkout?step=${checkoutStep}`
    : "/checkout"

  const checkoutButtonLink = customer ? checkoutPath : "/account"

  const isPendingApproval = cart?.approvals?.some(
    (approval) => approval?.status === ApprovalStatusType.PENDING
  )

  return (
    <Container className="flex flex-col gap-y-3 bg-[#F1FAF7] p-[25px] rounded-[20px]">
      <CartTotals />
      <Divider />
      {spendLimitExceeded && (
        <div className="flex items-center gap-x-2 bg-gray-600/30 p-3 rounded-md shadow-borders-base">
          <ExclamationCircle className="text-orange-500 w-fit overflow-visible" />
          <p className="text-white text-xs">
            This order exceeds your spending limit.
            <br />
            Please contact your manager for approval.
          </p>
        </div>
      )}
      <LocalizedClientLink
          className="mt-[20px]"
        href={checkoutButtonLink}
        data-testid="checkout-button"
      >
        <Button
            variant={"transparent"}
          className="w-full p-y-[12px] border-[1px] border-[solid] h-10 rounded-full shadow-none !border-[#00667B] !text-[#00667B] !bg-transparent font-bold text-[20px]"
          disabled={spendLimitExceeded}
        >
          {customer
            ? spendLimitExceeded
              ? t('spendingLimitExceeded')
              : t('checkout')
            : t('logInToCheckout')}
        </Button>
      </LocalizedClientLink>
      {/*{!!customer && (
        <RequestQuoteConfirmation>
          <Button
            className="w-full h-10 rounded-full shadow-borders-base"
            variant="secondary"
            disabled={isPendingApproval}
          >
            Request Quote
          </Button>
        </RequestQuoteConfirmation>
      )}
      {!customer && (
        <RequestQuotePrompt>
          <Button
            className="w-full h-10 rounded-full shadow-borders-base"
            variant="secondary"
            disabled={isPendingApproval}
          >
            Request Quote
          </Button>
        </RequestQuotePrompt>
      )}*/}
      {/*<CartToCsvButton cart={cart} />*/}
      {/*<Button*/}
      {/*  onClick={handleEmptyCart}*/}
      {/*  className="w-full h-10 rounded-full shadow-borders-base"*/}
      {/*  variant="secondary"*/}
      {/*  disabled={isPendingApproval}*/}
      {/*>*/}
      {/*  Empty Cart*/}
      {/*</Button>*/}
    </Container>
  )
}

export default Summary
