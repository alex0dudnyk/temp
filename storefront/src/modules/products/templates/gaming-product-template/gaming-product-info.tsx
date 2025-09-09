"use client"

import { getProductPrice } from "@/lib/util/get-product-price"
import { HttpTypes } from "@medusajs/types"
import { useQuantity } from "./quantity-context"

interface GamingProductInfoProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

export default function GamingProductInfo({ product, region, variantId }: GamingProductInfoProps) {
  const variant = product.variants?.find((v) => v.id === variantId)
  const { variantPrice } = getProductPrice({ product, variantId })
  const { selectedQuantity, setSelectedQuantity } = useQuantity()
  
  const inventoryQuantity = variant?.inventory_quantity || 0

  const maxQuantity = Math.min(inventoryQuantity, 1000000)
  const minQuantity = 100

  const popularAmounts = [300, 700, 900, 10000]

  const formatPrice = (price: number) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 2,
    }).format(price)
  }

  const formatQuantity = (quantity: number) => {
    if (quantity >= 1000) {
      return `${(quantity / 1000).toFixed(0)}K`
    }
    return quantity.toString()
  }

  const calculateTotalPrice = () => {
    if (!variantPrice) return 0
    return (variantPrice.calculated_amount / 100) * (selectedQuantity / 1000)
  }

  return (
    <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
      <h3 className="text-2xl font-bold text-white mb-6">Price: {formatQuantity(selectedQuantity)} Coins</h3>
      
      {/* Price and Quantity Inputs */}
      <div className="grid grid-cols-2 gap-4 mb-6">
        <div>
          <label className="block text-gray-400 text-sm mb-2">Price per 1K</label>
          <div className="bg-gray-600/50 border border-gray-500 rounded-lg p-4 text-2xl font-bold text-white">
            {variantPrice ? formatPrice(variantPrice.calculated_amount / 100) : 'N/A'}
          </div>
        </div>
        <div>
          <label className="block text-gray-400 text-sm mb-2">Quantity</label>
          <div className="bg-gray-600/50 border border-gray-500 rounded-lg p-4 text-2xl font-bold text-white">
            {formatQuantity(selectedQuantity)}
          </div>
        </div>
      </div>

      {/* Min quantity info */}
      <div className="flex justify-between text-sm text-gray-400 mb-4">
        <span>Min: 1S</span>
        <span>Min Qty.: 100K</span>
      </div>

      {/* Quantity slider */}
      <div className="mb-6">
        <input
          type="range"
          min={minQuantity}
          max={maxQuantity}
          value={selectedQuantity}
          onChange={(e) => setSelectedQuantity(Number(e.target.value))}
          className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider"
          style={{
            background: `linear-gradient(to right, #3b82f6 0%, #3b82f6 ${((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100}%, #374151 ${((selectedQuantity - minQuantity) / (maxQuantity - minQuantity)) * 100}%, #374151 100%)`
          }}
        />
      </div>

      {/* Popular amounts */}
      <div className="mb-6">
        <p className="text-sm text-gray-400 mb-3">Popular Amounts:</p>
        <div className="flex gap-2 flex-wrap">
          {popularAmounts.map((amount) => (
            <button
              key={amount}
              onClick={() => setSelectedQuantity(amount)}
              className={`
                px-4 py-2 rounded-lg text-sm font-medium transition-colors duration-200
                ${selectedQuantity === amount
                  ? 'bg-blue-600 text-white'
                  : 'bg-gray-600/50 text-gray-300 hover:bg-gray-600'
                }
              `}
            >
              {formatQuantity(amount)}
            </button>
          ))}
        </div>
      </div>

      {/* Stock info */}
      <div className="text-right text-sm text-gray-400">
        In Stock: {formatQuantity(maxQuantity)}
      </div>
    </div>
  )
}
