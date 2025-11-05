import { useTranslation } from "@/hooks/use-translation"
import { HttpTypes } from "@medusajs/types"
import RangeInput from "../range-input"
import { MAX_THOUSANDS_IN_STOCK, MAX_THOUSANDS, MIN_THOUSANDS } from "@/lib/constants"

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

  const minQuantity = 1;
  const maxQuantity = Math.min(variant.inventory_quantity || 0, MAX_THOUSANDS_IN_STOCK)

  const requiredQuantity =
    typeof variant.metadata?.required_quantity === "number"
      ? variant.metadata.required_quantity
      : 1

  // Clamp packs when updating from input (50–8000)
  const handleChange = (value: number) => {
    const clamped = Math.min(Math.max(value, MIN_THOUSANDS), MAX_THOUSANDS)
    onChange(clamped)
  }

  return (
    <>
      <RangeInput
        coinsInPack={requiredQuantity}
        minQuantity={minQuantity}
        maxQuantity={maxQuantity}
        selectedQuantity={selectedQuantity}
        onChange={handleChange}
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
