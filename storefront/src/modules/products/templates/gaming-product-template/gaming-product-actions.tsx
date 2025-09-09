"use client"

import { addToCartEventBus } from "@/lib/data/cart-event-bus"
import { getProductPrice } from "@/lib/util/get-product-price"
import { HttpTypes } from "@medusajs/types"
import { useState } from "react"
import { useRouter } from "next/navigation"
import { useQuantity } from "./quantity-context"

interface GamingProductActionsProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

export default function GamingProductActions({ product, region, variantId }: GamingProductActionsProps) {
  const variant = product.variants?.find((v) => v.id === variantId)
  const { variantPrice } = getProductPrice({ product, variantId })
  const { selectedQuantity } = useQuantity()
  const [isAdding, setIsAdding] = useState(false)
  const router = useRouter()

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
    return (variantPrice.calculated_amount) * (selectedQuantity / 1000)
  }

  const handleBuyNow = async () => {
    if (!variant?.id) {
      alert('Product variant not available')
      return
    }

    try {
      setIsAdding(true)

      // Add to cart with the selected quantity
      addToCartEventBus.emitCartAdd({
        lineItems: [
          {
            productVariant: {
              ...variant,
              product,
            },
            quantity: selectedQuantity,
          },
        ],
        regionId: region.id,
      })

      // Redirect to cart page
      router.push('/cart')
    } catch (error) {
      console.error('Error during purchase:', error)
      alert('Error occurred during purchase. Please try again.')
    } finally {
      setIsAdding(false)
    }
  }

  return (
    <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
      {/* Total Price Display */}
      <div className="text-center mb-8">
        <div className="text-4xl font-bold text-white mb-2">
          {formatPrice(calculateTotalPrice())} USD
        </div>
        <div className="text-lg text-gray-300">
          Buy {formatQuantity(selectedQuantity)} Coins
        </div>
      </div>

      {/* Buy Now Button */}
      <button
        onClick={handleBuyNow}
        disabled={isAdding}
        className="w-full bg-gradient-to-r from-orange-500 to-orange-600 hover:from-orange-600 hover:to-orange-700 disabled:from-gray-500 disabled:to-gray-600 text-white font-bold py-4 px-8 rounded-lg transition-all duration-200 transform hover:scale-105 disabled:scale-100 shadow-lg disabled:cursor-not-allowed"
      >
        {isAdding ? 'Adding to Cart...' : 'Buy Now'}
      </button>

    </div>
  )
}
