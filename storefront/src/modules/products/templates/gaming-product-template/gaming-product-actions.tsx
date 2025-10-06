"use client"

import { addToCartEventBus } from "@/lib/data/cart-event-bus"
import { getVariantPrice } from "@/lib/util/get-variant-price"
import { HttpTypes } from "@medusajs/types"
import { useState } from "react"
import { useRouter } from "next/navigation"
import { useQuantity } from "./quantity-context"
import { useTheme } from "@/lib/context/theme-context"
import { useTranslation } from "@/hooks/use-translation"

interface GamingProductActionsProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

const calculatePrice = (variant: HttpTypes.StoreProductVariant, quantity: number) => {
  const requiredPrice = variant.calculated_price?.calculated_amount || variant.calculated_price?.original_amount || 0;
  return (quantity * requiredPrice)
}

export default function GamingProductActions({ product, region, variantId }: GamingProductActionsProps) {
  const { t } = useTranslation()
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
    requiredQuantity = 1
  }

  // todo: rework
  const formatPrice = (price: number) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 2,
    }).format(price)
  }

  const formatQuantity = (quantity: number) => {
    // if (quantity >= 1000) {
    //   return `${(quantity / 1000).toFixed(0)}K`
    // }
    return quantity.toString()
  }


  const calculateTotalPrice = () => {
    const requiredPrice = variant?.calculated_price?.calculated_amount || variant?.calculated_price?.original_amount || 0;
    return (selectedQuantity * requiredPrice)


    // if (!variantPrice) return 0
    // const price = variantPrice.calculated_price_number / requiredQuantity * selectedQuantity
    // return Math.floor(price * 100) / 100 // Ensures 2 decimal places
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

    console.log("selectedQuantity", selectedQuantity)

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

      // open side card insted to redirect to card
      // Redirect to cart page
      // router.push('/cart')
    } catch (error) {
      console.error('Error during purchase:', error)
      alert('Error occurred during purchase. Please try again.')
    } finally {
      setIsAdding(false)
    }
  }

  return (
    <div className="flex flex-col justify-center items-center rounded-[20px] bg-gray-600/30 theme-card p-8 border transition-colors duration-200 h-full">
      <div className="text-center mb-5">
        <div className="text-5xl font-semibold text-primary mb-5">
          {variantPrice ? formatPrice(calculateTotalPrice()) : "$0.00"}
          <span className="ml-2 text-xl text-[rgba(0,0,0,0.5)]">USD</span>
        </div>

        <p className="text-[rgba(0,0,0,0.5)] mb-2">{t("estimatedDeliveryTime")}</p>
        <p>Buy {formatQuantity(selectedQuantity)} {product.type?.value || 'Coins'}</p>
      </div>

      <button
        onClick={handleBuyNow}
        disabled={isAdding}
        className="w-full bg-gradient-to-r from-[#00D05D] to-[#04AD9F] border border-[#00667B] disabled:from-gray-500 disabled:to-gray-600 text-[white] font-medium py-3 rounded-full transition-all duration-200 hover:opacity-75 disabled:scale-100 disabled:cursor-not-allowed"
      >
        {isAdding ? t('addingToCart') : t('buyNow')}
      </button>
    </div>
  )
}
