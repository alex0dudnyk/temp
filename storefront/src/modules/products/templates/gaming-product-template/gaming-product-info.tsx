"use client"

import { getVariantPrice } from "@/lib/util/get-variant-price"
import { HttpTypes } from "@medusajs/types"
import { useState, useEffect, useMemo } from "react"
import { useSearchParams } from "next/navigation"
import { useTheme } from "@/lib/context/theme-context"
import { useQuantity } from "./quantity-context"
import { useTranslation } from "@/hooks/use-translation"

interface GamingProductInfoProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

const popularAmounts = [300000, 700000, 900000, 10000000]

const calculatePrice = (variant: HttpTypes.StoreProductVariant, quantity: number) => {
  const requiredPrice = variant.calculated_price?.calculated_amount || variant.calculated_price?.original_amount || 0;
  return (quantity * requiredPrice)
}


export default function GamingProductInfo({
  product,
  region,
  variantId,
}: GamingProductInfoProps) {
  const { t } = useTranslation()
  const { theme } = useTheme()
  const searchParams = useSearchParams()
  const quantityFromUrl = Number(searchParams.get("quantity"))

  const { selectedQuantity, setSelectedQuantity } = useQuantity()

  useEffect(() => {
    setSelectedQuantity(quantityFromUrl || 1)
  }, [quantityFromUrl])

  const variant = useMemo(
    () => product.variants?.find((v) => v.id === variantId),
    [product.variants, variantId]
  )

  if (!variant) {
    return null
  }

  console.log("variant", variant)

  const variantPrice = useMemo(() => getVariantPrice(variant), [variant])

  const [selectedPrice, setSelectedPrice] = useState(0.1)

  const [inputPrice, setInputPrice] = useState(selectedPrice.toFixed(2))
  const [inputQuantity, setInputQuantity] = useState(
    selectedQuantity.toString()
  )
  const [isPriceFocused, setIsPriceFocused] = useState(false)
  const [isQuantityFocused, setIsQuantityFocused] = useState(false)

  const requiredQuantity =
    typeof variant.metadata?.required_quantity === "number"
      ? variant.metadata.required_quantity
      : 1
  const minQuantity = 1
  const required_Quantity = (variant?.metadata?.required_quantity as number) || 1
  const maxQuantity = variant.inventory_quantity

  useEffect(() => {
    const priceStr = selectedPrice.toFixed(2)
    if (!isPriceFocused && inputPrice !== priceStr) setInputPrice(priceStr)
  }, [selectedPrice, isPriceFocused, inputPrice])

  useEffect(() => {
    const quantityStr = selectedQuantity.toString()
    if (!isQuantityFocused && inputQuantity !== quantityStr)
      setInputQuantity(quantityStr)
  }, [selectedQuantity, isQuantityFocused, inputQuantity])

  useEffect(() => {
    if (!isQuantityFocused) {
      const price = calculatePrice(selectedQuantity)
      if (price !== selectedPrice) setSelectedPrice(price)
    }
  }, [selectedQuantity, variantPrice, requiredQuantity, isQuantityFocused])

  const handlePriceBlur = () => {
    const value = Math.max(0.1, Number(inputPrice))
    const newPrice = +value.toFixed(2)
    if (newPrice !== selectedPrice) {
      setSelectedPrice(newPrice)
    }
    const calculatedQuantity = Math.max(
      minQuantity,
      Math.min(
        maxQuantity,
        Math.ceil(
          value /
            (variantPrice
              ? variantPrice.calculated_price_number / requiredQuantity
              : 1)
        )
      )
    )
    if (calculatedQuantity !== selectedQuantity) {
      setSelectedQuantity(calculatedQuantity)
    }
  }

  const calculatePrice = (quantity: number) => {
    if (!variantPrice) {
      return 0
    }

    return (
      Math.floor(
        (variantPrice.calculated_price_number / requiredQuantity) *
          quantity *
          100
      ) / 100
    )
  }

  const handleQuantityBlur = () => {
    const value = Math.max(
      minQuantity,
      Math.min(maxQuantity, Number(inputQuantity))
    )

    if (value !== selectedQuantity) {
      setSelectedQuantity(value)
    }
    const newPrice = calculatePrice(value)
    if (newPrice !== selectedPrice) {
      setSelectedPrice(newPrice)
    }
  }

  const handleSliderChange = (value: number) => {
    // const roundedValue = Math.max(
    //   minQuantity,
    //   Math.min(maxQuantity, Math.ceil(value))
    // )
    setSelectedQuantity(value)
    setSelectedPrice(calculatePrice(value))
  }

  const formatQuantity = (quantity: number) => {
    if (quantity >= 1000) return `${(quantity / 1000).toFixed(0)}K`
    return quantity.toString()
  }

  console.log("minQuantity", minQuantity)
  console.log("maxQuantity", maxQuantity)

  return (
    <div className="bg-gray-600/30 rounded-[20px] p-8 border border-gray-500 hover:border-blue-500 transition-colors duration-200 theme-card">
      <div className="flex items-start justify-between">
        <div className="flex-1">
          <div className="flex items-center mb-5 text-2xl font-semibold">
            <p className="mr-2">Price:</p>
            <p className="text-primary">
              {formatQuantity(requiredQuantity)}{" "}
              {product.type?.value || "Coins"}
            </p>
            <hr className="mx-5 flex-1 border-[rgba(0,0,0,0.2)]" />
            <p className="text-primary">
              {variantPrice
                ? "$" + variantPrice.calculated_price_number.toFixed(2)
                : "N/A"}
            </p>
          </div>

          <div className="w-full bg-[#D9F6E8] rounded-[20px] mb-6 grid grid-cols-[7fr_10fr] text-center text-xl font-semibold border border-[#C3DDD1]">
            <input
              name={"price"}
              type="number"
              min={0.1}
              step={0.01}
              value={inputPrice}
              onChange={(e) => setInputPrice(e.target.value)}
              onFocus={() => setIsPriceFocused(true)}
              onBlur={() => {
                setIsPriceFocused(false)
                handlePriceBlur()
              }}
              className="
                flex items-center justify-center text-center bg-transparent border-none outline-none
                [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield]
              "
            />
            <div className="grid place-items-center bg-[#BDEFDB] outline outline-1 outline-[#9BC6B4] rounded-[20px] py-4">
              <input
                name={"quantity"}
                type="number"
                min={minQuantity}
                max={maxQuantity}
                value={inputQuantity}
                onChange={(e) => setInputQuantity(e.target.value)}
                onFocus={() => setIsQuantityFocused(true)}
                onBlur={() => {
                  setIsQuantityFocused(false)
                  handleQuantityBlur()
                }}
                className="
                  flex items-center justify-center text-center bg-transparent border-none outline-none w-full
                  [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield]
                "
              />
            </div>
          </div>

          <div className="mb-6">
            <div className="relative">
              <input
                type="range"
                min={minQuantity}
                max={maxQuantity}
                step={minQuantity}
                value={selectedQuantity}
                onChange={(e) => handleSliderChange(Number(e.target.value))}
                className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider theme-slider mb-4"
                // style={{
                //   background:
                //     maxQuantity > minQuantity
                //       ? `linear-gradient(to right, var(--fc-accent, #10B981) 0%, var(--fc-accent, #10B981) ${
                //           ((selectedQuantity - minQuantity) /
                //             (maxQuantity - minQuantity)) *
                //           100
                //         }%, var(--fc-green-light, #D1FAE5) ${
                //           ((selectedQuantity - minQuantity) /
                //             (maxQuantity - minQuantity)) *
                //           100
                //         }%, var(--fc-green-light, #D1FAE5) 100%)`
                //       : "var(--fc-green-light, #D1FAE5)",
                // }}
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

          <div className="flex justify-between items-center">
            <div className="flex items-center gap-2">
              <p className="text-sm opacity-70">Popular Amounts:</p>
              {popularAmounts.map((amount, index) => (
                <p
                  key={index}
                  className="text-sm popular-price-badge rounded-full px-[6px] py-[2px]"
                >
                  {formatQuantity(amount)}
                </p>
              ))}
            </div>
            <div className="text-sm">
              <span className="opacity-70">Delivery methods:</span> Comfort
              Trade
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
