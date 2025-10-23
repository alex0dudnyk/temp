import { retrieveCustomer } from "@/lib/data/customer"
import ItemsPreviewTemplate from "@/modules/cart/templates/preview"
import CheckoutTotals from "@/modules/checkout/components/checkout-totals"
import PromotionCode from "@/modules/checkout/components/promotion-code"
import Review from "@/modules/checkout/components/review"
import { B2BCart } from "@/types"
import { Container } from "@medusajs/ui"

const CheckoutSummary = async ({ cart }: { cart: B2BCart }) => {
  const customer = await retrieveCustomer()

  return (
    <Container className="sticky top-2 h-fit w-full flex flex-col small:mt-10">
      <ItemsPreviewTemplate
        items={cart?.items}
        currencyCode={cart.currency_code}
      />
      <CheckoutTotals cartOrOrder={cart} />
      <PromotionCode cart={cart} />
      <Review cart={cart} customer={customer} />
    </Container>
  )
}

export default CheckoutSummary
