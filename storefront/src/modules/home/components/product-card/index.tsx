"use client"

import { useTranslation } from "@/hooks/use-translation"
import { MIN_THOUSANDS } from "@/lib/constants"
import { getVariantPrice } from "@/lib/util/get-variant-price"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import ThemeButton from "@/modules/common/components/theme-button"
import VariantQuantityRangeInput from "@/modules/common/components/variant-quantity-range-input"
import { VariantPriceHistory } from "@/types/price-history"
import { HttpTypes } from "@medusajs/types"
import { useMemo, useState } from "react"
import { PriceChart } from "../area-chart"

interface ProductCardProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variant: HttpTypes.StoreProductVariant
  priceHistoryBuckets?: VariantPriceHistory[][]
}

const popularAmounts = [300000, 700000, 900000, 1000000]

const formatQuantity = (quantity: number) => {
  if (quantity >= 1000) {
    return `${(quantity / 1000).toFixed(0)}K`
  }
  return quantity.toString()
}

export default function ProductCard({
  product,
  region,
  variant,
  priceHistoryBuckets,
}: ProductCardProps) {
  const { t } = useTranslation()
  const variantPrice = getVariantPrice(variant)

  const requiredQuantity =
    typeof variant.metadata?.required_quantity === "number"
      ? variant.metadata.required_quantity
      : 1

  // State for quantity and price
  const [selectedQuantity, setSelectedQuantity] = useState(MIN_THOUSANDS)

  const calculatePrice = useMemo(
    () => selectedQuantity * (variantPrice?.calculated_price_number || 0),
    [selectedQuantity]
  )

  // Popular amount button handler
  const handlePopularAmountClick = (amount: number) => () => {
    setSelectedQuantity(amount / requiredQuantity)
  }

  const productImageUrl = product.images?.[0]?.url || product.thumbnail

  return (
    <div className="grid grid-rows-1 lg:grid-cols-[383fr_257fr] gap-6">
      {/* Product Card */}
      <div className="shadow-md bg-gray-600/30 rounded-[20px] p-[20px] border border-gray-500 hover:border-blue-500 transition-colors duration-200 theme-card flex-1">
        <div className="flex flex-col">
          <div className="flex justify-between items-center">
            <div className="flex items-center gap-4 mb-7">
              {productImageUrl ? (
                <div className="w-17 h-17 rounded-[20px] overflow-hidden flex-shrink-0">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img
                    src={productImageUrl}
                    alt={variant.title || product.title}
                    className="w-full h-full object-cover"
                  />
                </div>
              ) : (
                <div className="w-16 h-16 rounded-[20px] bg-gray-200 flex items-center justify-center">
                  <span className="text-2xl">🎮</span>
                </div>
              )}
              <div>
                <h3 className="text-2xl font-bold mb-1">
                  {variant.title || product.title}
                </h3>
                <p className="text-sm">
                  <span className="opacity-70">Delivery methods:</span> Comfort
                  Trade
                </p>
              </div>
            </div>

            <div className="text-right mb-6 text-primary">
              <div className="mb-2">
                <div className="flex items-center gap-5">
                  <p className="text-xl font-medium">
                    {formatQuantity(selectedQuantity * requiredQuantity)}{" "}
                    {product.type?.value || t("coins")}
                  </p>
                  <p className="text-2xl">-</p>
                  <p className="text-4xl font-bold">
                    {variantPrice ? `$${calculatePrice.toFixed(2)}` : "N/A"}
                  </p>
                </div>
              </div>
            </div>
          </div>

          <div className="mb-6">
            <div className="relative mb-2"></div>

            <VariantQuantityRangeInput
              variant={variant}
              selectedQuantity={selectedQuantity}
              onChange={setSelectedQuantity}
            />

            <p className="text-sm opacity-70">{t("estimatedDeliveryTime")}</p>
          </div>

          {product.tags && product.tags.length > 0 && (
            <div className="mb-6">
              <div className="flex gap-2 flex-wrap">
                {product.tags.map((tag) => (
                  <span
                    key={tag.id}
                    className="px-3 py-1 rounded-full text-xs font-medium theme-product-tag"
                  >
                    #{tag.value}
                  </span>
                ))}
              </div>
            </div>
          )}

          <div className="flex justify-between items-center justify-self-end">
            <div className="flex items-center gap-2">
              <p className="text-sm opacity-70">Popular Amounts:</p>
              {popularAmounts.map((amount, index) => (
                <button
                  key={index}
                  className="text-sm popular-price-badge rounded-full px-[6px] py-[2px]"
                  onClick={handlePopularAmountClick(amount)}
                >
                  {formatQuantity(amount)}
                </button>
              ))}
            </div>

            <LocalizedClientLink
              href={`/products/${product.handle}/${variant.id}?quantity=${selectedQuantity}`}
            >
              <ThemeButton variant="action">{t("more")}</ThemeButton>
            </LocalizedClientLink>
          </div>
        </div>
      </div>

      {/* Price Chart - Desktop: right side, Mobile: below */}
      <div
        className="w-full flex-shrink-0 rounded-[20px]"
        style={{ backgroundColor: "rgba(255, 255, 255, 0.5)" }}
      >
        <PriceChart
          variant={variant}
          priceHistoryBuckets={priceHistoryBuckets ?? []}
        />
      </div>
    </div>
  )
}
