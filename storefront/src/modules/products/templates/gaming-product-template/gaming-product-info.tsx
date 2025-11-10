"use client"

import { useTranslation } from "@/hooks/use-translation"
import { MAX_THOUSANDS, MIN_THOUSANDS } from "@/lib/constants"
import { CustomNativeInput } from "@/lib/form"
import { GamingProductInfo_FormSchema } from "@/lib/schemas"
import { buildPureDigit, normalizeCoins, normalizePrice } from "@/lib/util"
import { getVariantPrice } from "@/lib/util/get-variant-price"
import VariantQuantityRangeInput from "@/modules/common/components/variant-quantity-range-input"
import { HttpTypes } from "@medusajs/types"
import { useMemo } from "react"
import { useFormContext } from "react-hook-form"

const formatQuantity = (quantity: number | string) => {
  if (+quantity >= 1000) {
    return `${(+quantity / 1000).toFixed(0)}K`
  }
  return quantity.toString()
}

interface GamingProductInfoProps {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variantId: string
}

const popularAmounts = [300000, 700000, 900000, 1000000]

export default function GamingProductInfo({
  product,
  region,
  variantId,
}: GamingProductInfoProps) {
  const { t } = useTranslation()

  const variant = useMemo(
    () => product.variants?.find((v) => v.id === variantId),
    [product.variants, variantId]
  )

  if (!variant) {
    return null
  }

  const maxQuantityPacks = variant?.inventory_quantity || 0
  const variantPrice = useMemo(() => getVariantPrice(variant), [variant])
  const packPrice = variantPrice?.calculated_price_number || 0
  const requiredQuantity = (variant.metadata?.required_quantity as number) || 1
  const maxQuantity = maxQuantityPacks * requiredQuantity

  const {
    watch,
    setValue,
    formState: { errors },
  } = useFormContext<GamingProductInfo_FormSchema>()

  const coins = watch("coins")
  const price = watch("price")
  const packs = watch("packs")

  const handleCoinsChange = (e: any) => {
    const thousandsRaw = +buildPureDigit(
      e.target.value || e.currentTarget.value
    )
    if (isNaN(thousandsRaw)) return
    const thousands = Math.min(thousandsRaw, MAX_THOUSANDS)
    const nextCoins = thousands * 1000
    setValue("coins", nextCoins)
  }
  const handlePriceChange = (e: any) => {
    const raw = e.target.value || e.currentTarget.value
    const numeric = Number(raw)
    if (!isNaN(numeric)) {
      const maxPriceAllowed =
        ((MAX_THOUSANDS * 1000) / requiredQuantity) * packPrice
      const clampedPrice = Math.min(numeric, maxPriceAllowed)
      setValue("price", clampedPrice)
    } else if (raw === "") {
      // allow blank input
      setValue("price", 0)
    }
  }

  const applyCoinsValue = (userCoins: number) => {
    const data = {
      userCoins,
      maxStock: maxQuantity,
      coinsInPack: requiredQuantity,
      pricePerPack: packPrice,
    }
    const { correctCoins, correctPrice } = normalizeCoins(data)
    setValue("coins", correctCoins)
    setValue("price", +correctPrice.toFixed(2))
    setValue("packs", correctCoins / requiredQuantity)
  }

  const handleCoinsBlur = (e: any) => {
    let thousands = Number(e.target.value)
    thousands = Math.min(Math.max(thousands, MIN_THOUSANDS), MAX_THOUSANDS)
    const userCoins = thousands * 1000
    applyCoinsValue(userCoins)
  }

  const handlePopularSelect = (amountCoins: number) => {
    applyCoinsValue(amountCoins)
  }

  const handlePriceBlur = (e: any) => {
    const raw = e.target.value
    let userPrice = Number(raw)
    if (isNaN(userPrice) || packPrice === 0) return

    // Clamp price based on thousands limits
    const minPriceAllowed =
      ((MIN_THOUSANDS * 1000) / requiredQuantity) * packPrice
    const maxPriceAllowed =
      ((MAX_THOUSANDS * 1000) / requiredQuantity) * packPrice
    userPrice = Math.min(Math.max(userPrice, minPriceAllowed), maxPriceAllowed)

    const data = {
      userPrice,
      maxStock: maxQuantity,
      coinsInPack: requiredQuantity,
      pricePerPack: packPrice,
    }
    const { correctCoins, correctPrice } = normalizePrice(data)

    setValue("coins", correctCoins)
    setValue("price", +correctPrice.toFixed(2))
    setValue("packs", correctCoins / requiredQuantity)
  }

  //const hasError = !!errors.price || !!errors.coins || !!errors.packs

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

          <div
            className={`w-full mb-4 grid grid-cols-[7fr_10fr] text-center text-xl font-bold text-[#2B4C3F]`}
          >
            <span>Price: $</span>
            <span>Quantity: K</span>
          </div>

          {/* price */}
          <div className="w-full bg-[#D9F6E8] rounded-[20px] mb-6 grid grid-cols-[7fr_10fr] text-center text-xl font-semibold border border-[#C3DDD1]">
            <CustomNativeInput
              type={"number"}
              value={price}
              autoComplete={"off"}
              name="price"
              onChange={handlePriceChange}
              onBlur={handlePriceBlur}
              onKeyDown={(e: any) => {
                if (e.key === "Enter") {
                  e.preventDefault()
                  e.stopPropagation()
                  handlePriceBlur(e)
                }
              }}
              className="
      flex items-center justify-center text-center bg-transparent border-none outline-none
      [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield] custom-input
    "
            />

            {/* coins */}
            <div className="grid place-items-center bg-[#BDEFDB] outline outline-1 outline-[#9BC6B4] rounded-[20px] py-4">
              <div className="relative w-full">
                <CustomNativeInput
                  name="coins"
                  autoComplete={"off"}
                  value={Math.floor((coins || 0) / 1000)}
                  type={"number"}
                  onChange={handleCoinsChange}
                  onBlur={handleCoinsBlur}
                  onKeyDown={(e: any) => {
                    if (e.key === "Enter") {
                      e.preventDefault()
                      e.stopPropagation()
                      handleCoinsBlur(e)
                    }
                  }}
                  className="
          flex items-center justify-center text-center bg-transparent border-none outline-none w-full pr-6
          [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield] custom-input
        "
                />
              </div>
            </div>
          </div>

          <div className="mb-6">
            <div className="relative">
              <VariantQuantityRangeInput
                variant={variant}
                selectedQuantity={packs}
                onChange={(value) => {
                  setValue("packs", value)
                  setValue("coins", value * requiredQuantity)
                  setValue("price", +(value * packPrice).toFixed(2))
                }}
              />
            </div>
          </div>

          {errors.coins && (
            <p className="text-red-500 text-sm mt-1">{errors.coins.message}</p>
          )}

          {errors.price && (
            <p className="text-red-500 text-sm mt-1">{errors.price.message}</p>
          )}

          <div className="flex justify-between items-center">
            <div className="flex items-center gap-2">
              <p className="text-sm opacity-70">Popular Amounts:</p>
              {popularAmounts.map((amount, index) => (
                <button
                  type={"button"}
                  key={index}
                  value={amount}
                  onClick={() => handlePopularSelect(amount)}
                  className="text-sm popular-price-badge rounded-full px-[6px] py-[2px]"
                >
                  {formatQuantity(amount.toString())}
                </button>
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
