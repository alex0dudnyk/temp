import { useTranslation } from "@/hooks/use-translation"
import { HttpTypes } from "@medusajs/types"
import RangeInput from "../range-input"

const formatQuantity = (quantity: number) => {
  if (quantity >= 1000) {
    return `${(quantity / 1000).toFixed(0)}K`
  }
  return quantity.toString()
}

const VariantQuantityRangeInput = ({
  variant,
  onChange,
  selectedQuantity,
}: {
  variant: HttpTypes.StoreProductVariant
  onChange: (value: number) => void
  selectedQuantity: number
}) => {
  const { t } = useTranslation()

  console.log("variant", variant)

  const minQuantity = 1
  const maxQuantity = variant.inventory_quantity || 0
  const requiredQuantity =
    typeof variant.metadata?.required_quantity === "number"
      ? variant.metadata.required_quantity
      : 1

  return (
    <>
      <RangeInput
        coinsInPack={requiredQuantity}
        minQuantity={minQuantity}
        maxQuantity={maxQuantity}
        selectedQuantity={selectedQuantity}
        onChange={onChange}
      />

      <div className="flex justify-between text-sm opacity-70 mb-2">
        <span>
          {t("required")}: {formatQuantity(requiredQuantity)}
        </span>
        <span>
          {t("inStock")}: {formatQuantity(maxQuantity * requiredQuantity)}
        </span>
      </div>
    </>
  )
}

export default VariantQuantityRangeInput
