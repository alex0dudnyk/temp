"use client"

import { addToCartEventBus } from "@/lib/data/cart-event-bus"
import { getVariantPrice } from "@/lib/util/get-variant-price"
import { HttpTypes } from "@medusajs/types"
import { useState } from "react"
import { useRouter } from "next/navigation"
import { useQuantity } from "./quantity-context"
import { useTheme } from "@/lib/context/theme-context"

interface GamingProductActionsProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

export default function GamingProductActions({ product, region, variantId }: GamingProductActionsProps) {
  const { theme } = useTheme()
  const variant = product.variants?.find((v) => v.id === variantId)
  const variantPrice = getVariantPrice(variant!)
  const { selectedQuantity } = useQuantity()
  const [isAdding, setIsAdding] = useState(false)
  const router = useRouter()

  let requiredQuantity = 1
  
  if (typeof variant?.metadata?.required_quantity === 'number') {
    requiredQuantity = variant.metadata.required_quantity
  } else {
    if (product.collection?.title?.toLowerCase().includes('wow')) {
      const titleMatch = variant?.title?.match(/(\d+)/)
      requiredQuantity = titleMatch ? parseInt(titleMatch[1]) : 1000
    } else if (product.collection?.title?.toLowerCase().includes('fifa')) {
      requiredQuantity = 2000
    } else {
      requiredQuantity = 1000
    }
  }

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
    return variantPrice.calculated_price_number * selectedQuantity
  }

  const getThemeStyles = () => {
    if (theme === 'wow') {
      return {
        card: 'bg-yellow-600/10 border-yellow-500/30',
        price: 'text-yellow-400',
        quantity: 'text-yellow-300',
        button: 'bg-gradient-to-r from-yellow-500 to-yellow-600 hover:from-yellow-600 hover:to-yellow-700'
      }
    } else {
      return {
        card: 'bg-green-600/10 border-green-500/30',
        price: 'text-green-400',
        quantity: 'text-green-300',
        button: 'bg-gradient-to-r from-green-500 to-green-600 hover:from-green-600 hover:to-green-700'
      }
    }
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
    <div className={`${getThemeStyles().card} rounded-xl p-8 border transition-colors duration-200`}>
      <div className="text-center mb-8">
        <div className={`text-4xl font-bold mb-2 ${getThemeStyles().price}`}>
          {variantPrice ? formatPrice(calculateTotalPrice()) : "$0.00"} USD
        </div>
        <div className={`text-lg ${getThemeStyles().quantity}`}>
          Buy {formatQuantity(selectedQuantity * requiredQuantity)} {product.type?.value || 'Coins'}
        </div>
      </div>

      <button
        onClick={handleBuyNow}
        disabled={isAdding}
        className={`w-full ${getThemeStyles().button} disabled:from-gray-500 disabled:to-gray-600 text-white font-bold py-4 px-8 rounded-lg transition-all duration-200 transform hover:scale-105 disabled:scale-100 shadow-lg disabled:cursor-not-allowed`}
      >
        {isAdding ? 'Adding to Cart...' : 'Buy Now'}
      </button>
    </div>
  )
}
