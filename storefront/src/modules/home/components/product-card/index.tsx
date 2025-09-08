"use client"

import { getVariantPrice } from "@/lib/util/get-variant-price"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import { HttpTypes } from "@medusajs/types"
import { useState } from "react"

interface ProductCardProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variant: HttpTypes.StoreProductVariant
}

export default function ProductCard({
  product,
  region,
  variant,
}: ProductCardProps) {
  const inventoryQuantity =
    product.variants?.reduce((acc, variant) => {
      return acc + (variant?.inventory_quantity || 0)
    }, 0) || 0

  const maxQuantity = variant.inventory_quantity || 0
  const minQuantity = 1
  const [selectedQuantity, setSelectedQuantity] = useState(minQuantity)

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

  const variantPrice = getVariantPrice(variant)

  // Get product image URL
  const productImageUrl = product.images?.[0]?.url || product.thumbnail

  return (
    <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500 hover:border-blue-500 transition-colors duration-200 theme-card">
      <div className="flex items-start justify-between">
        {/* Left side - Product info */}
        <div className="flex-1">
          <div className="flex items-center gap-4 mb-6">
            {productImageUrl ? (
              <div className="w-16 h-16 rounded-lg overflow-hidden flex-shrink-0">
                <img
                  src={productImageUrl}
                  alt={variant.title || product.title}
                  className="w-full h-full object-cover"
                />
              </div>
            ) : (
              <div className="w-16 h-16 rounded-lg bg-gray-200 flex items-center justify-center">
                <span className="text-2xl">🎮</span>
              </div>
            )}
            <div>
              <h3 className="text-2xl font-bold mb-2">
                {variant.title || product.title}
              </h3>
              <p className="text-sm opacity-70">
                Estimated Delivery Time: 2-4 hours
              </p>
            </div>
          </div>

          {/* Quantity slider */}
          <div className="mb-6">
            <div className="flex justify-between text-sm opacity-70 mb-2">
              <span>Min Qty: {minQuantity}</span>
              <span>In Stock: {variant.inventory_quantity || 0}</span>
            </div>
            <input
              type="range"
              min={minQuantity}
              max={maxQuantity}
              value={selectedQuantity}
              onChange={(e) => handleSliderChange(Number(e.target.value))}
              className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider theme-slider"
              style={{
                background: maxQuantity > minQuantity ? `linear-gradient(to right, var(--fifa-accent, #10B981) 0%, var(--fifa-accent, #10B981) ${
                  ((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100
                }%, var(--fifa-green-light, #D1FAE5) ${
                  ((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100
                }%, var(--fifa-green-light, #D1FAE5) 100%)` : 'var(--fifa-green-light, #D1FAE5)',
              }}
            />
          </div>

          {/* Product tags */}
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
        </div>

        {/* Right side - Amount, Price and action */}
        <div className="flex flex-col items-end justify-between min-w-[200px]">
          <div className="text-right mb-6">
            <div className="mb-2">
              <div className="flex items-center gap-2 mb-4">
                <p className="text-sm opacity-70">
                  Amount:
                </p>
                <p className="text-2xl font-bold">
                  {formatQuantity(selectedQuantity)}
                </p>
              </div>
              <div className="flex items-center gap-2">
                <p className="text-sm opacity-70">
                  Price:
                </p>
                <p className="text-2xl font-bold">
                  {variantPrice ? "$" + (variantPrice.calculated_price_number * selectedQuantity).toFixed(2) : "N/A"}
                </p>
              </div>
            </div>
          </div>

          <LocalizedClientLink
            href={`/products/${product.handle}/${variant.id}?quantity=${selectedQuantity}`}
            className="bg-blue-600 hover:bg-blue-700 text-white font-bold py-3 px-8 rounded-lg transition-colors duration-200 theme-more-button"
          >
            More
          </LocalizedClientLink>
        </div>
      </div>
    </div>
  )
}
