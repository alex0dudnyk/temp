"use client"

import { getVariantPrice } from "@/lib/util/get-variant-price"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import { HttpTypes } from "@medusajs/types"
import {useCallback, useState} from "react"
import {Theme, useTheme} from "@/lib/context/theme-context"
import { useTranslation } from "@/hooks/use-translation"
import PriceChart from "../area-chart"
import {clx} from "@medusajs/ui";

interface ProductCardProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variant: HttpTypes.StoreProductVariant
}

const popularAmounts = [300000, 700000, 900000, 10000000]

const formatQuantity = (quantity: number) => {
  if (quantity >= 1000) {
    return `${(quantity / 1000).toFixed(0)}K`
  }
  return quantity.toString()
}


const calculatePrice = (variant: HttpTypes.StoreProductVariant, currentCoins: number) => {
  const minCoins = variant?.metadata?.required_quantity as number || 1;
  const minPrice = variant?.calculated_price?.calculated_amount || 1;

  if (!minCoins || !minPrice) return 0
  return (currentCoins / minCoins) * minPrice;
}

const getBadgeStyles = (theme: Theme) => {
  if (theme === "wow") {
    return {
      badge: "bg-yellow-600 text-white",
      arrow: "border-t-yellow-600",
    }
  } else {
    return {
      badge: "bg-green-600 text-white",
      arrow: "border-t-green-600",
    }
  }
}

export default function ProductCard({
  product,
  region,
  variant,
}: ProductCardProps) {
  const [isSliderFocused, setIsSliderFocused] = useState(false)
  const { theme } = useTheme()
  const { t } = useTranslation()
  const inventoryQuantity =
    product.variants?.reduce((acc, variant) => {
      return acc + (variant?.inventory_quantity || 0)
    }, 0) || 0

  const variantPrice = getVariantPrice(variant)

  let requiredQuantity

  if (typeof variant.metadata?.required_quantity === "number") {
    requiredQuantity = variant.metadata.required_quantity
  } else {
    requiredQuantity = 1
  }
  const maxQuantity = variant.inventory_quantity || 0
  const minQuantity = variantPrice?.calculated_price_number || 1
  const [selectedQuantity, setSelectedQuantity] = useState(minQuantity)

  const handleSliderChange = (value: number) => {
    const roundedValue = Math.round(value)
    setSelectedQuantity(roundedValue)
  }

  const getBadgePosition = useCallback(() => {
    if (maxQuantity === minQuantity) return 0
    const percentage =
        ((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100
    return Math.min(100, Math.max(0, percentage))
  }, [selectedQuantity, minQuantity, maxQuantity])


  const productImageUrl = product.images?.[0]?.url || product.thumbnail

  const handlePopularAmountClick = (amount: number) => (_: any) => {
    const minCoins: any = variant?.metadata?.required_quantity || 1;
    const minPrice = variant?.calculated_price?.calculated_amount || 1;
    const currentPrice = (amount / minCoins) * minPrice
    currentPrice && setSelectedQuantity(currentPrice)
  }

  return (
    <div className="grid grid-rows-1 lg:grid-cols-[7fr_4fr] gap-6">
      {/* Product Card */}
      <div className="bg-gray-600/30 rounded-[20px] p-[20px] border border-gray-500 hover:border-blue-500 transition-colors duration-200 theme-card flex-1">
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
                  {/* Translation needed */}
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
                    {variantPrice
                      ? "$" +
                        (
                          //variantPrice.calculated_price_number *
                          selectedQuantity
                        ).toFixed(2)
                      : "N/A"}
                  </p>
                </div>
              </div>
            </div>
          </div>

          <div className="mb-6">
            <div className="relative mb-2">
            <div
              className={clx("absolute -top-8 transform -translate-x-[50%] z-10 opacity-0", { "opacity-100": isSliderFocused})}
              style={{ left: `${getBadgePosition()}%` }}
            >
              <div className={`${getBadgeStyles(theme!).badge} px-3 py-1 rounded-lg text-sm font-medium shadow-lg whitespace-nowrap`}>
                {formatQuantity(selectedQuantity * requiredQuantity)} {product.type?.value || t('coins')}
              </div>
              <div className={`absolute top-full left-1/2 transform -translate-x-1/2 w-0 h-0 border-l-4 border-r-4 border-t-4 border-transparent ${getBadgeStyles().arrow}`}></div>
            </div>
            </div>

            <input
              type="range"
              min={minQuantity}
              max={maxQuantity}
              value={selectedQuantity}
              onChange={(e) => handleSliderChange(Number(e.target.value))}
              onMouseEnter={() => setIsSliderFocused(true)}
              onMouseLeave={() => setIsSliderFocused(false)}

              className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider theme-slider mb-4"
              style={{
                background:
                  maxQuantity > minQuantity
                    ? `linear-gradient(to right, var(--fc-accent, #10B981) 0%, var(--fc-accent, #10B981) ${
                        ((selectedQuantity - minQuantity) /
                          (maxQuantity - minQuantity)) *
                        100
                      }%, var(--fc-green-light, #D1FAE5) ${
                        ((selectedQuantity - minQuantity) /
                          (maxQuantity - minQuantity)) *
                        100
                      }%, var(--fc-green-light, #D1FAE5) 100%)`
                    : "var(--fc-green-light, #D1FAE5)",
              }}
            />

            <div className="flex justify-between text-sm opacity-70 mb-2">
              <span>
                {t("required")}: {formatQuantity(requiredQuantity)}
              </span>
              <span>
                {t("inStock")}:{" "}
                {formatQuantity(
                  (variant.inventory_quantity || 0) * requiredQuantity
                )}
              </span>
            </div>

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
              {/* Add a translation*/}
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
              className="text-[white] grid place-items-center h-10 px-10 rounded-full transition-colors duration-200 theme-more-button"
            >
              {t("more")}
            </LocalizedClientLink>
          </div>
        </div>
      </div>

      {/* Price Chart - Desktop: right side, Mobile: below */}
      <div
        className="lg:w-96 w-full flex-shrink-0 rounded-[20px]"
        style={{ backgroundColor: "rgba(255, 255, 255, 0.5)" }}
      >
        <PriceChart />
      </div>
    </div>
  )
}
