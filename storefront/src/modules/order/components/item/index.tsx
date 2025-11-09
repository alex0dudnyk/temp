import { HttpTypes } from "@medusajs/types"
import { Text } from "@medusajs/ui"

import LineItemOptions from "@/modules/common/components/line-item-options"
import PlaceholderImage from "@/modules/common/icons/placeholder-image"
import ItemTotalPrice from "./item-total-price"

type ItemProps = {
  item: HttpTypes.StoreOrderLineItem
  order: HttpTypes.StoreOrder
}

const Item = ({ item, order }: ItemProps) => {
  const requiredQuantity: number =
    (item.variant?.metadata?.required_quantity as number) || 0

  // Format amount
  function formatAmount(amount: number | null | undefined) {
    if (amount === null || amount === undefined) {
      return ""
    }

    return amount / 1000 + "K"
  }

  //todo: fix in ThumbnailClient
  return (
    <tr className="flex gap-x-4">
      <td className="">
        {/*<ThumbnailClient thumbnail={item.thumbnail} size="square" />*/}
        <div className="bg-green-100 rounded-[20px] ">
          {item.thumbnail || item.product?.thumbnail ? (
            <img
              src={item.thumbnail || item.product?.thumbnail || ""}
              loading={"lazy"}
              alt={"cart item icon"}
              className={"rounded-[20px] w-[80px] h-[80px] object-cover"}
            />
          ) : (
            <PlaceholderImage size={80} />
          )}
        </div>
      </td>

      <td className="flex flex-col w-full">
        <div>
          <Text className="font-normal" data-testid="product-name">
            {item.product_title}
          </Text>

          <LineItemOptions
            variant={item.variant}
            data-testid="product-variant"
            hide-amount={true}
          />
        </div>

        <div className="flex justify-between w-full">
          <div>
            <Text className="text-xs">
              <span data-testid="product-quantity">
                {requiredQuantity
                  ? formatAmount(item.quantity * requiredQuantity)
                  : item.quantity + "x"}
              </span>{" "}
            </Text>
          </div>

          <div>
            <ItemTotalPrice item={item} currencyCode={order.currency_code} />
          </div>
        </div>
      </td>
    </tr>
  )
}

export default Item
