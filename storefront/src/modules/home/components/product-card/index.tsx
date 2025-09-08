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

  const maxQuantity = Math.min(inventoryQuantity, 10000)
  const minQuantity = 200
  const [selectedQuantity, setSelectedQuantity] = useState(1000)

  const popularAmounts = [300, 700, 900, 10000]

  const getProductIcon = (title: string) => {
    const lowerTitle = title.toLowerCase()
    if (lowerTitle.includes("gold")) {
      return "🪙"
    }
    if (lowerTitle.includes("item")) {
      return "⚔️"
    }
    if (lowerTitle.includes("coin")) {
      return "🪙"
    }
    return "🎮"
  }

  const formatQuantity = (quantity: number) => {
    if (quantity >= 1000) {
      return `${(quantity / 1000).toFixed(0)}K`
    }
    return quantity.toString()
  }

  const variantPrice = getVariantPrice(variant)

  const calculatedPrice = variantPrice
    ? Math.round(
        variantPrice.calculated_price_number * selectedQuantity * 100
      ) / 100
    : 0

  return (
    <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500 hover:border-blue-500 transition-colors duration-200">
      <div className="flex items-start justify-between">
        {/* Left side - Product info */}
        <div className="flex-1">
          <div className="flex items-center gap-4 mb-6">
            <div className="text-4xl">{getProductIcon(product.title)}</div>
            <div>
              <h3 className="text-2xl font-bold text-white mb-2">
                {product.title}
              </h3>
              <p className="text-gray-400 text-sm">
                Estimated Delivery Time: 2-4 hours
              </p>
            </div>
          </div>

          {/* Quantity slider */}
          <div className="mb-6">
            <div className="flex justify-between text-sm text-gray-400 mb-2">
              <span>Min Qty: {formatQuantity(minQuantity)}</span>
              <span>In Stock: {formatQuantity(maxQuantity)}</span>
            </div>
            <input
              type="range"
              min={minQuantity}
              max={maxQuantity}
              value={selectedQuantity}
              onChange={(e) => setSelectedQuantity(Number(e.target.value))}
              className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider"
              style={{
                background: `linear-gradient(to right, #3b82f6 0%, #3b82f6 ${
                  ((selectedQuantity - minQuantity) /
                    (maxQuantity - minQuantity)) *
                  100
                }%, #374151 ${
                  ((selectedQuantity - minQuantity) /
                    (maxQuantity - minQuantity)) *
                  100
                }%, #374151 100%)`,
              }}
            />
          </div>

          {/* Popular amounts */}
          <div className="mb-6">
            <p className="text-sm text-gray-400 mb-3">Popular Amounts</p>
            <div className="flex gap-2 flex-wrap">
              {popularAmounts.map((amount) => (
                <button
                  key={amount}
                  onClick={() => setSelectedQuantity(amount)}
                  className={`
                    px-4 py-2 rounded-lg text-sm font-medium transition-colors duration-200
                    ${
                      selectedQuantity === amount
                        ? "bg-blue-600 text-white"
                        : "bg-gray-600/50 text-gray-300 hover:bg-gray-600"
                    }
                  `}
                >
                  {formatQuantity(amount)}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Right side - Price and action */}
        <div className="flex flex-col items-end justify-between min-w-[200px]">
          <div className="text-right mb-6">
            <p className="text-gray-400 text-sm mb-1">
              {formatQuantity(selectedQuantity)} Coins
            </p>
            <p className="text-2xl font-bold text-white">
              {calculatedPrice ? "$" + calculatedPrice : "N/A"}
            </p>
          </div>

          <LocalizedClientLink
            href={`/products/${product.handle}/${variant.id}?quantity=${selectedQuantity}`}
            className="bg-blue-600 hover:bg-blue-700 text-white font-bold py-3 px-8 rounded-lg transition-colors duration-200"
          >
            More
          </LocalizedClientLink>
        </div>
      </div>
    </div>
  )
}
