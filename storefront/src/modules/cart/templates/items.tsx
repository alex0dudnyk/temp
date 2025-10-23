import { getCartApprovalStatus } from "@/lib/util/get-cart-approval-status"
import { convertToLocale } from "@/lib/util/money"
import ItemFull from "@/modules/cart/components/item-full"
import { B2BCart } from "@/types/global"
import { StoreCartLineItem } from "@medusajs/types"
import { clx, Container, Divider, Text } from "@medusajs/ui"
import { useMemo } from "react"
import PromotionCode from "@/modules/checkout/components/promotion-code"

type ItemsTemplateProps = {
  cart: B2BCart
  showBorders?: boolean
  showTotal?: boolean
  isSideCart?: boolean
}

const ItemsTemplate = ({
  cart,
  showBorders = true,
  isSideCart = false,
}: ItemsTemplateProps) => {
  const items = cart?.items

  if (!items) return null

  // const totalQuantity = useMemo(
  //   () => cart?.items?.reduce((acc, item) => acc + item.quantity, 0),
  //   [cart?.items]
  // )

  const { isPendingAdminApproval, isPendingSalesManagerApproval } =
    getCartApprovalStatus(cart)

  const isPendingApproval =
    isPendingAdminApproval || isPendingSalesManagerApproval

  return (
    <div className="flex flex-col gap-y-2 w-full">
      <Container
        className={clx(
          "flex flex-col gap-[20px] w-full h-full p-[30px] bg-[#F1FAF7] rounded-[20px]",
          {
            "shadow-none": !showBorders,
          }
        )}
      >
        {items.map((item: StoreCartLineItem, index) => (
          <>
            <ItemFull
              disabled={isPendingApproval}
              currencyCode={cart.currency_code}
              showBorders={showBorders}
              key={item.id}
              cart={cart}
              item={
                item as StoreCartLineItem & {
                  metadata?: { note?: string }
                }
              }
            />

              {index < items.length - 1 && <Divider />}
          </>
        ))}

        {/*......... accordion promotion code block ..........*/}
        {!isSideCart && <PromotionCode cart={cart} />}
      </Container>
    </div>
  )
}

export default ItemsTemplate
