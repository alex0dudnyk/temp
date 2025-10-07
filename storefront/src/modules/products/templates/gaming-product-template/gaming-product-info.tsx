"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
import { getVariantPrice } from "@/lib/util/get-variant-price"
import VariantQuantityRangeInput from "@/modules/common/components/variant-quantity-range-input"
import { HttpTypes } from "@medusajs/types"
import { useSearchParams } from "next/navigation"
import { useEffect, useMemo, useState } from "react"
import { useQuantity } from "./quantity-context"

const formatQuantity = (quantity: number) => {
  if (quantity >= 1000) {
    return `${(quantity / 1000).toFixed(0)}K`
  }
  return quantity.toString()
}

interface GamingProductInfoProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

const popularAmounts = [300000, 700000, 900000, 10000000]

export default function GamingProductInfo({
  product,
  region,
  variantId,
}: GamingProductInfoProps) {
  const { t } = useTranslation()
  const { theme } = useTheme()
  const searchParams = useSearchParams()
  const quantityFromUrl = Number(searchParams.get("quantity"))

  const variant = useMemo(
    () => product.variants?.find((v) => v.id === variantId),
    [product.variants, variantId]
  )

  if (!variant) {
    return null
  }
  const maxQuantity = variant.inventory_quantity || 0
  const variantPrice = useMemo(() => getVariantPrice(variant), [variant])
  const requiredQuantity =
    typeof variant.metadata?.required_quantity === "number"
      ? variant.metadata.required_quantity
      : 1

  const [selectedPrice, setSelectedPrice] = useState(
    variantPrice?.calculated_price_number || 0
  )
  const { selectedQuantity, setSelectedQuantity } = useQuantity()

  useEffect(() => {
    if (selectedQuantity < requiredQuantity / 1000) {
      setSelectedQuantity(requiredQuantity / 1000)
    }
  }, [selectedQuantity])

  const [inputPrice, setInputPrice] = useState(selectedPrice)
  const [inputQuantity, setInputQuantity] = useState(selectedQuantity)

  const requiredQuantityK = requiredQuantity / 1000

  const pricePerPackage = variantPrice?.calculated_price_number || 0

  const getRoundedToRequiredQuantity = (quantity: number) => {
    return (
      Math.max(1, Math.floor(quantity / requiredQuantityK)) * requiredQuantityK
    )
  }

  const getRoundedToPricePerPackage = (price: number) =>
    Math.max(0.1, Math.floor(price / pricePerPackage)) * pricePerPackage

  const setNormalizedQuantity = (quantity: number) => {
    const roundedQuantity = getRoundedToRequiredQuantity(quantity)
    setSelectedQuantity(roundedQuantity)
    setInputQuantity(roundedQuantity)

    const price = getRoundedToPricePerPackage(
      (roundedQuantity / requiredQuantityK) * pricePerPackage
    )
    setSelectedPrice(price)
    setInputPrice(price)
  }
  const setNormalizedPrice = (price: number) => {
    const roundedPrice = getRoundedToPricePerPackage(price)

    setSelectedPrice(roundedPrice)
    setInputPrice(roundedPrice)

    const roundedQuantity = getRoundedToRequiredQuantity(
      (roundedPrice / pricePerPackage) * requiredQuantityK
    )
    setSelectedQuantity(roundedQuantity)
    setInputQuantity(roundedQuantity)
  }

  const onPriceBlur = () => {
    setNormalizedPrice(inputPrice)
  }
  const onQuantityBlur = () => {
    setNormalizedQuantity(inputQuantity)
  }
  const onQuantityRangeInputChange = (value: number) => {
    setNormalizedQuantity(value)
  }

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
              onChange={(e) => {
                setInputPrice(Number(e.target.value))
              }}
              onBlur={() => onPriceBlur()}
              className="
                flex items-center justify-center text-center bg-transparent border-none outline-none
                [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield]
              "
            />
            <div className="grid place-items-center bg-[#BDEFDB] outline outline-1 outline-[#9BC6B4] rounded-[20px] py-4">
              <div className="relative w-full">
                <input
                  name={"quantity"}
                  type="number"
                  min={1}
                  step={1}
                  value={inputQuantity}
                  onChange={(e) => {
                    const raw = Number(e.target.value)
                    const val = Number.isFinite(raw)
                      ? Math.max(1, Math.floor(raw))
                      : 1
                    setInputQuantity(val)
                  }}
                  onBlur={() => onQuantityBlur()}
                  className="
                    flex items-center justify-center text-center bg-transparent border-none outline-none w-full pr-6
                    [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield]
                  "
                />
                <span className="pointer-events-none absolute right-2 top-1/2 -translate-y-1/2 text-ui-fg-subtle">
                  K
                </span>
              </div>
            </div>
          </div>

          <div className="mb-6">
            <div className="relative">
              <VariantQuantityRangeInput
                variant={variant}
                selectedQuantity={selectedQuantity}
                onChange={(value) => onQuantityRangeInputChange(value)}
              />
            </div>
          </div>

          <div className="flex justify-between items-center">
            <div className="flex items-center gap-2">
              <p className="text-sm opacity-70">Popular Amounts:</p>
              {popularAmounts.map((amount, index) => (
                <p
                  key={index}
                  onClick={() => {
                    setNormalizedQuantity(amount)
                  }}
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
