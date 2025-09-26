import { HttpTypes } from "@medusajs/types"
import { getPricesForVariant } from "./get-product-price"

export const getVariantPrice = (variant: HttpTypes.StoreProductVariant) => {
  const variantPrice = getPricesForVariant(variant)

  if (!variantPrice) {
    return null
  }

  return {
    calculated_price_number: Number(variantPrice.calculated_price_number),
    currency_code: variantPrice.currency_code,
  }
}
