import { removeCoinsAmountInTitle } from "@/lib/util/remove-coins-amount-in-title"
import { HttpTypes } from "@medusajs/types"
import { Text } from "@medusajs/ui"

type LineItemOptionsProps = {
  variant: HttpTypes.StoreProductVariant | undefined
  "hide-amount"?: boolean
  "data-testid"?: string
  "data-value"?: HttpTypes.StoreProductVariant
}

const LineItemOptions = ({
  variant,
  "hide-amount": hideAmount,
  "data-testid": dataTestid,
  "data-value": dataValue,
}: LineItemOptionsProps) => {
  return (
    <Text
      data-testid={dataTestid}
      data-value={dataValue}
      className="inline-block text-xs text-ui-fg-subtle w-full overflow-hidden text-ellipsis"
    >
      {hideAmount ? removeCoinsAmountInTitle(variant?.title) : variant?.title}
    </Text>
  )
}

export default LineItemOptions
