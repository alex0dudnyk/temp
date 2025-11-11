"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
import { addToCartEventBus } from "@/lib/data/cart-event-bus"
import { HttpTypes } from "@medusajs/types"
import { useRouter } from "next/navigation"
import { useState } from "react"
import { useQuantity } from "./quantity-context"
import { getCurrentCoinsPrice, getVariantPrice } from "@/lib/util"

interface GamingProductActionsProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

export default function GamingProductActions({
  product,
  region,
  variantId,
}: GamingProductActionsProps) {
  const { t } = useTranslation()
  const { theme } = useTheme()
  const variant = product.variants?.find((v) => v.id === variantId)
  const variantPrice = getVariantPrice(variant!)
  const { selectedQuantity } = useQuantity()
  const [isAdding, setIsAdding] = useState(false)
  const router = useRouter()

  const requiredQuantity =
    typeof variant?.metadata?.required_quantity === "number"
      ? variant.metadata.required_quantity
      : 1

  // todo: rework
  const formatPrice = (price: number) => {
    return new Intl.NumberFormat("en-US", {
      style: "currency",
      currency: "USD",
      minimumFractionDigits: 2,
    }).format(price)
  }

  const getThemeStyles = () => {
    if (theme === "wow") {
      return {
        card: "bg-yellow-600/10 border-yellow-500/30",
        price: "text-yellow-400",
        quantity: "text-yellow-300",
        button:
          "bg-gradient-to-r from-yellow-500 to-yellow-600 hover:from-yellow-600 hover:to-yellow-700",
      }
    } else {
      return {
        card: "bg-green-600/10 border-green-500/30",
        price: "text-green-400",
        quantity: "text-green-300",
        button:
          "bg-gradient-to-r from-green-500 to-green-600 hover:from-green-600 hover:to-green-700",
      }
    }
  }

  const handleBuyNow = async () => {
    if (!variant?.id) {
      alert("Product variant not available")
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
            quantity: (selectedQuantity / requiredQuantity) * 1000,
          },
        ],
        regionId: region.id,
      })
    } catch (error) {
      console.error("Error during purchase:", error)
      alert("Error occurred during purchase. Please try again.")
    } finally {
      setIsAdding(false)
    }
  }

  return (
    <div className="flex flex-col justify-center items-center rounded-[20px] bg-gray-600/30 theme-card p-8 border transition-colors duration-200 h-full">
      <div className="text-center mb-5">
        <div className="text-5xl font-semibold text-primary mb-5">
{/*
          {`$${getCurrentCoinsPrice({ selectedQuantity, variantPrice: variantPrice?.calculated_price_number })}`}
*/}

          {variantPrice
            ? formatPrice(
                ((selectedQuantity *
                  (variantPrice.calculated_price_number || 0)) /
                  requiredQuantity) *
                  1000
              )
            : "$0.00"}
          <span className="ml-2 text-xl text-[rgba(0,0,0,0.5)]">USD</span>
        </div>

        <p className="text-[rgba(0,0,0,0.5)] mb-2">
          {t("estimatedDeliveryTime")}
        </p>
        <p>
          Buy {selectedQuantity * 1000} {product.type?.value || "Coins"}
        </p>
      </div>

      <button
        onClick={handleBuyNow}
        disabled={isAdding}
        className="w-full bg-gradient-to-r from-[#00D05D] to-[#04AD9F] border border-[#00667B] disabled:from-gray-500 disabled:to-gray-600 text-[white] font-medium py-3 rounded-full transition-all duration-200 hover:opacity-75 disabled:scale-100 disabled:cursor-not-allowed"
      >
        {isAdding ? t("addingToCart") : t("buyNow")}
      </button>
    </div>
  )
}
