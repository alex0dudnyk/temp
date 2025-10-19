"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
import { debounce } from "lodash"
import {
  getCurrentCoinsPrice,
  getVariantPrice,
} from "@/lib/util/get-variant-price"
import VariantQuantityRangeInput from "@/modules/common/components/variant-quantity-range-input"
import { HttpTypes } from "@medusajs/types"
import { useSearchParams } from "next/navigation"
import { useEffect, useMemo, useState, useCallback, useRef } from "react"
import { useQuantity } from "./quantity-context"
import { useForm } from "react-hook-form"
import { z } from "zod"
import { zodResolver } from "@hookform/resolvers/zod"
import {
  GamingProductInfo_FormSchema,
  gamingProductInfo_Schema,
} from "@/lib/schemas"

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

const popularAmounts = [30000, 70000, 90000, 100000]

type SchemaType = z.infer<GamingProductInfo_FormSchema>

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

  const maxQuantityPacks = variant?.inventory_quantity || 0
  const variantPrice = useMemo(() => getVariantPrice(variant), [variant])
  const packPrice = variantPrice?.calculated_price_number || 0
  const requiredQuantity = (variant.metadata?.required_quantity as number) || 1

  const schema = gamingProductInfo_Schema({
    minQuantity: requiredQuantity,
    maxPacks: variant.inventory_quantity || 0,
    priceForMinQuantity: variantPrice?.calculated_price_number || 0,
  })

  const {
    register,
    watch,
    setValue,
    handleSubmit,
    formState: { errors },
  } = useForm<SchemaType>({
    resolver: zodResolver(schema),
    mode: "onChange",
    reValidateMode: "onChange",
    defaultValues: {
      price: getCurrentCoinsPrice({
        selectedQuantity: quantityFromUrl || requiredQuantity,
        variantPrice: variantPrice?.calculated_price_number,
      }),
      coins: quantityFromUrl * requiredQuantity || requiredQuantity,
      packs: quantityFromUrl || 1,
    },
  })

  const price = watch("price")
  const coins = watch("coins")
  const packs = watch("packs")

  // ..... price ...... //
  useEffect(() => {
    const newPacks = Math.round(price / packPrice)
    const newCoins = newPacks * requiredQuantity
    if (newPacks !== packs)
      setValue("packs", Math.min(newPacks, maxQuantityPacks), {
        shouldValidate: true,
      })
    if (newCoins !== coins)
      setValue("coins", newCoins, { shouldValidate: true })
  }, [price])

  // ..... coins ...... //
  useEffect(() => {
    const newPacks = Math.round(coins / requiredQuantity)
    const newPrice = newPacks * packPrice
    if (newPacks !== packs)
      setValue("packs", Math.min(newPacks, maxQuantityPacks), { shouldValidate: true })
    if (newPrice !== price) setValue("price", newPrice, { shouldValidate: true })
  }, [coins])

  // ..... packs ...... //
  useEffect(() => {
    const newPrice = packs * packPrice
    const newCoins = packs * requiredQuantity
    if (newPrice !== price)
      setValue("price", newPrice, { shouldValidate: true })
    if (newCoins !== coins) setValue("coins", newCoins, { shouldValidate: true })
  }, [packs])



  const hasError = !!errors.price || !!errors.coins || !!errors.packs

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

          <div className={`w-full mb-4 grid grid-cols-[7fr_10fr] text-center text-xl font-bold ${
              hasError ? "text-red-600" : "text-[#2B4C3F]"
          }`}>
            <span>Price: $</span>
            <span>Quantity: K</span>
          </div>

          {/* price */}
          <div className="w-full bg-[#D9F6E8] rounded-[20px] mb-6 grid grid-cols-[7fr_10fr] text-center text-xl font-semibold border border-[#C3DDD1]">
            <input
              type="number"
              min={0.1}
              {...register("price", { valueAsNumber: true })}
              className="
      flex items-center justify-center text-center bg-transparent border-none outline-none
      [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield]
    "
            />
            {/* coins */}
            <div className="grid place-items-center bg-[#BDEFDB] outline outline-1 outline-[#9BC6B4] rounded-[20px] py-4">
              <div className="relative w-full">
                <input
                  type="number"
                  {...register("coins", { valueAsNumber: true })}
                  min={requiredQuantity}
                  step={requiredQuantity}
                  max={maxQuantityPacks * requiredQuantity}
                  className="
          flex items-center justify-center text-center bg-transparent border-none outline-none w-full pr-6
          [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:m-0 [appearance:textfield]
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
                onChange={(value) => setValue("packs", value as number)}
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
                <p
                  key={index}
                  onClick={() => {
                    setValue("coins", amount, { shouldValidate: true })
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
