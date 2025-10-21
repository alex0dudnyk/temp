import { getCartApprovalStatus } from "@/lib/util/get-cart-approval-status"
import { convertToLocale } from "@/lib/util/money"
import ItemFull from "@/modules/cart/components/item-full"
import { B2BCart } from "@/types/global"
import { StoreCartLineItem } from "@medusajs/types"
import { Container, Text } from "@medusajs/ui"
import { useMemo } from "react"

type ItemsTemplateProps = {
  cart: B2BCart
  showBorders?: boolean
  showTotal?: boolean
}

const ItemsTemplate = ({ cart, showBorders = true }: ItemsTemplateProps) => {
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
    <div className="w-full flex flex-col gap-y-2">
      <div className="flex flex-col gap-y-2 w-full">
        {items.map((item: StoreCartLineItem) => (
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
        ))}
      </div>
    </div>
  )
}

export default ItemsTemplate
