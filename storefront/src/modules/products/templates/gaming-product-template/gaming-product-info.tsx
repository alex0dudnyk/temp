"use client"

import { getVariantPrice } from "@/lib/util/get-variant-price"
import { HttpTypes } from "@medusajs/types"
import { useState } from "react"
import { useTheme } from "@/lib/context/theme-context"
import { useQuantity } from "./quantity-context"
import { useTranslation } from "@/hooks/use-translation"

interface GamingProductInfoProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

export default function GamingProductInfo({ product, region, variantId }: GamingProductInfoProps) {
  const { t } = useTranslation()
  const { theme } = useTheme()
  const variant = product.variants?.find((v) => v.id === variantId)
  const variantPrice = getVariantPrice(variant!)
  const { selectedQuantity, setSelectedQuantity } = useQuantity()

  let requiredQuantity = 1
  const popularAmounts = [300000, 700000, 900000, 10000000]
  
  if (typeof variant?.metadata?.required_quantity === 'number') {
    requiredQuantity = variant.metadata.required_quantity
  } else {
    requiredQuantity = 1
  }

  const maxQuantity = variant?.inventory_quantity || 0
  const minQuantity = 1

  const handleSliderChange = (value: number) => {
    const roundedValue = Math.round(value)
    setSelectedQuantity(roundedValue)
  }

  const formatQuantity = (quantity: number) => {
    if (quantity >= 1000) {
      return `${(quantity / 1000).toFixed(0)}K`
    }
    return quantity.toString()
  }

  const getBadgePosition = () => {
    if (maxQuantity <= minQuantity) return 0
    return ((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100
  }

  const getBadgeStyles = () => {
    if (theme === 'wow') {
      return {
        badge: 'bg-yellow-600 text-white',
        arrow: 'border-t-yellow-600'
      }
    } else {
      return {
        badge: 'bg-green-600 text-white',
        arrow: 'border-t-green-600'
      }
    }
  }

  const productImageUrl = product.images?.[0]?.url || product.thumbnail

  return (
    <div className="bg-gray-600/30 rounded-[20px] p-8 border border-gray-500 hover:border-blue-500 transition-colors duration-200 theme-card">
      <div className="flex items-start justify-between">
        <div className="flex-1">
          {/* Translation needed */}
          <div className="flex items-center mb-5 text-2xl font-semibold">
            <p className="mr-2">Price:</p>
            <p className="mr-5 text-primary">{formatQuantity(requiredQuantity)} {product.type?.value || 'Coins'}</p>
            <hr className="flex-1 border-[rgba(0,0,0,0.2)]" />
            <p className="ml-5 text-primary">{variantPrice ? "$" + (variantPrice.calculated_price_number).toFixed(2) : "N/A"}</p>
          </div>

          <div className="w-full bg-[#D9F6E8] rounded-[20px] mb-6 grid grid-cols-[7fr_10fr] text-center text-xl font-semibold border border-[#C3DDD1]">
            <div className="grid place-items-center">
              {variantPrice ? "$" + (variantPrice.calculated_price_number * selectedQuantity).toFixed(2) : "N/A"}
            </div>
            <div className="grid place-items-center bg-[#BDEFDB] outline outline-1 outline-[#9BC6B4] rounded-[20px] py-4">
              {formatQuantity(selectedQuantity * requiredQuantity)}
            </div>
          </div>

          <div className="mb-6">
            <div className="relative">
              <input
                type="range"
                min={minQuantity}
                max={maxQuantity}
                value={selectedQuantity}
                onChange={(e) => handleSliderChange(Number(e.target.value))}
                className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider theme-slider mb-4"
                style={{
                  background: maxQuantity > minQuantity ? `linear-gradient(to right, var(--fc-accent, #10B981) 0%, var(--fc-accent, #10B981) ${
                    ((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100
                  }%, var(--fc-green-light, #D1FAE5) ${
                    ((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100
                  }%, var(--fc-green-light, #D1FAE5) 100%)` : 'var(--fc-green-light, #D1FAE5)',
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
            </div>
          </div>

          {/*{product.tags && product.tags.length > 0 && (*/}
          {/*  <div className="mb-6">*/}
          {/*    <div className="flex gap-2 flex-wrap">*/}
          {/*      {product.tags.map((tag) => (*/}
          {/*        <span*/}
          {/*          key={tag.id}*/}
          {/*          className="px-3 py-1 rounded-full text-xs font-medium theme-product-tag"*/}
          {/*        >*/}
          {/*          #{tag.value}*/}
          {/*        </span>*/}
          {/*      ))}*/}
          {/*    </div>*/}
          {/*  </div>*/}
          {/*)}*/}

          <div className="flex justify-between items-center">
            <div className="flex items-center gap-2">
              {/* Add a translation*/}
              <p className="text-sm opacity-70">Popular Amounts:</p>
              {popularAmounts.map((amount, index) => (
                <p key={index} className="text-sm popular-price-badge rounded-full px-[6px] py-[2px]">
                  {formatQuantity(amount)}
                </p>
              ))}
            </div>

            <div className="text-sm">
              {/* Translation needed */}
              <span className="opacity-70">Delivery methods:</span> Comfort Trade
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
