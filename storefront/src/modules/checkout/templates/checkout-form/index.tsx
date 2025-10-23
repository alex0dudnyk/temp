import { listCartShippingMethods } from "@/lib/data/fulfillment"
import { listCartPaymentMethods } from "@/lib/data/payment"
import ApprovalStatusBanner from "@/modules/cart/components/approval-status-banner"
import SignInPrompt from "@/modules/cart/components/sign-in-prompt"
import Company from "@/modules/checkout/components/company"
import Payment from "@/modules/checkout/components/payment"
import Shipping from "@/modules/checkout/components/shipping"
import Button from "@/modules/common/components/button"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import UTurnArrowRight from "@/modules/common/icons/u-turn-arrow-right"
import { ApprovalStatusType, B2BCart, B2BCustomer } from "@/types"
import ContactDetails from "../../components/contact-details"

export default async function CheckoutForm({
  cart,
  customer,
}: {
  cart: B2BCart | null
  customer: B2BCustomer | null
}) {
  if (!cart) {
    return null
  }

  const shippingMethods = await listCartShippingMethods(cart.id)
  const paymentMethods = await listCartPaymentMethods(cart.region?.id ?? "")
  const requiresApproval =
    cart.company?.approval_settings?.requires_admin_approval ||
    cart.company?.approval_settings?.requires_sales_manager_approval

  if (!shippingMethods || !paymentMethods) {
    return null
  }

  return (
    <div>
      <div className="w-full grid grid-cols-1 gap-y-[40px] !bg-transparent">
        <LocalizedClientLink
          className="flex items-baseline gap-2 text-sm text-neutral-400 hover:text-neutral-500"
          href="/cart"
        >
          <Button variant="secondary" className="bg-white">
            <UTurnArrowRight />
            Back to shopping cart
          </Button>
        </LocalizedClientLink>

        {!customer ? <SignInPrompt /> : null}

        {cart.approval_status &&
          cart.approval_status.status !== ApprovalStatusType.APPROVED && (
            <ApprovalStatusBanner cart={cart} />
          )}

        {cart?.company && <Company cart={cart} />}

        {/* <ShippingAddress cart={cart} customer={customer} /> */}

        {/* <BillingAddress cart={cart} /> */}

        <ContactDetails cart={cart} customer={customer} />

        <Shipping cart={cart} availableShippingMethods={shippingMethods} />

        {(customer?.employee?.is_admin &&
          cart.approval_status?.status === ApprovalStatusType.APPROVED) ||
        !requiresApproval ? (
          <Payment cart={cart} availablePaymentMethods={paymentMethods} />
        ) : null}
      </div>
    </div>
  )
}
