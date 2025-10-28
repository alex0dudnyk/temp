"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
import { getPriceHistoryByVariantIds } from "@/lib/data/price-history"
import {
  getNonVisibleVariantIdsByIds,
  getOutOfStockVariantIdsByIds,
} from "@/lib/data/vendor"
import { PriceChart } from "@/modules/home/components/area-chart"
import ToggleSwitcher from "@/modules/home/components/toggle-switch"
import { GamingProductForm } from "@/modules/products/templates/gaming-product-template/gaming-product-form"
import { VariantPriceHistory } from "@/types/price-history"
import { HttpTypes } from "@medusajs/types"
import { notFound, useRouter } from "next/navigation"
import React, { useEffect, useState } from "react"

type GamingProductTemplateProps = {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  countryCode: string
  variantId: string
  initialQuantity?: number
}

const deliveryTime = {
  "Lower than 500K": "20 Mins - 40 Mins",
  "500K - 1M": "30 Mins - 1 Hour",
  "1M - 2M": "1 - 2 Hours",
  "2M - 5M": "2 - 4 Hours",
  "5M - 10M": "4 - 6 Hours",
  "10M - 20M": "6 - 12 Hours",
}

const allowedOptions = ["Platform"]

const GamingProductTemplate: React.FC<GamingProductTemplateProps> = ({
  product,
  region,
  countryCode,
  variantId,
  initialQuantity = 1,
}) => {
  const { t } = useTranslation()
  const { theme } = useTheme() || { theme: "fifa" as const }
  const router = useRouter()
  const [isClient, setIsClient] = useState(false)
  const [priceHistoryBuckets, setPriceHistoryBuckets] = useState<
    Record<string, VariantPriceHistory[][]>
  >({})

  useEffect(() => {
    setIsClient(true)
  }, [])

  useEffect(() => {
    const v = product.variants?.map((v) => v.id!).filter(Boolean) || []
    if (!v.length) return
    getPriceHistoryByVariantIds(v)
      .then((buckets) => {
        // Ensure the result is always Record<string, VariantPriceHistory[][]>
        // If the value is VariantPriceHistory[] instead of [][] per key, wrap in an array
        const normalized: Record<string, VariantPriceHistory[][]> = {}
        Object.entries(buckets).forEach(([key, val]) => {
          if (
            Array.isArray(val) &&
            (val.length === 0 || Array.isArray(val[0]))
          ) {
            // Already [][] type
            normalized[key] = val as VariantPriceHistory[][]
          } else {
            // Convert [VariantPriceHistory] => [[VariantPriceHistory]]
            normalized[key] = [val as VariantPriceHistory[]]
          }
        })
        setPriceHistoryBuckets(normalized)
      })
      .catch(() => setPriceHistoryBuckets({}))
  }, [product.id])

  const currentTheme = isClient ? theme || "fifa" : "fifa"

  if (!product || !product.id) {
    return notFound()
  }

  const variant = product.variants?.find((variant) => variant.id === variantId)
  const [effectiveVariant, setEffectiveVariant] = useState<
    HttpTypes.StoreProductVariant | undefined
  >(variant)
  const [selectedOptions, setSelectedOptions] = useState<
    Record<string, string>
  >({})

  useEffect(() => {
    if (variant?.options) {
      const options: Record<string, string> = {}
      variant.options.forEach((option) => {
        if (option.option?.title && option.value) {
          options[option.option.title.toLowerCase().trim()] = option.value
        }
      })
      setSelectedOptions(options)
    }
  }, [variant])

  // Adjust max stock to 0 if variant is non-visible or out-of-stock for current vendor channel
  useEffect(() => {
    const id = variant?.id
    if (!id) {
      setEffectiveVariant(variant)
      return
    }

    ;(async () => {
      try {
        const [nonVisible, oos] = await Promise.all([
          getNonVisibleVariantIdsByIds([id]),
          getOutOfStockVariantIdsByIds([id]),
        ])
        console.log("--------------------------------")
        console.log("nonVisible", nonVisible)
        console.log("oos", oos)
        console.log("--------------------------------")
        if ((nonVisible?.includes(id) || oos?.includes(id)) && variant) {
          setEffectiveVariant({ ...variant, inventory_quantity: 0 })
        } else {
          setEffectiveVariant(variant)
        }
      } catch {
        setEffectiveVariant(variant)
      }
    })()
  }, [variant?.id])

  const activeVariant = effectiveVariant ?? variant

  const getAllOptions = () => {
    const optionsMap: Record<string, string[]> = {}

    product.variants?.forEach((variant) => {
      variant.options?.forEach((option) => {
        if (option.option?.title && option.value) {
          const optionTitle = option.option.title.toLowerCase().trim()
          if (!optionsMap[optionTitle]) {
            optionsMap[optionTitle] = []
          }
          if (!optionsMap[optionTitle].includes(option.value)) {
            optionsMap[optionTitle].push(option.value)
          }
        }
      })
    })

    return optionsMap
  }

  const availableOptions = getAllOptions()

  const handleOptionChange = (optionTitle: string, value: string) => {
    const newOptions = { ...selectedOptions, [optionTitle]: value }
    setSelectedOptions(newOptions)

    const matchingVariant = product.variants?.find((variant) => {
      return variant.options?.every((option) => {
        if (!option.option?.title || !option.value) return true
        const optionTitleKey = option.option.title.toLowerCase().trim()
        return newOptions[optionTitleKey] === option.value
      })
    })

    if (matchingVariant) {
      router.push(
        `/products/${product.handle}/${matchingVariant.id}?quantity=${initialQuantity}`
      )
    }
  }

  return (
    <div className="min-h-screen page-background pt-[140px]">
      {/* Hero Section */}
      <div className="py-8">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="flex items-center gap-8">
            {/* Left - Product Image */}
            <div className="flex-shrink-0">
              <div className="w-32 h-32 bg-white rounded-full flex items-center justify-center shadow-2xl">
                {product.images?.[0]?.url || product.thumbnail ? (
                  <img
                    src={product.images?.[0]?.url || product.thumbnail || ""}
                    alt={activeVariant?.title || product.title}
                    className="w-24 h-24 object-cover rounded-full"
                  />
                ) : (
                  <div className="w-24 h-24 bg-gradient-to-br from-yellow-400 to-yellow-600 rounded-full flex items-center justify-center">
                    <span className="text-3xl">🪙</span>
                  </div>
                )}
              </div>
            </div>

            {/* Right - Product Info */}
            <div className="flex-1">
              <h1 className="text-2xl sm:text-3xl lg:text-4xl font-bold mb-4">
                {activeVariant?.title || product.title}
              </h1>
              <p className="text-lg max-w-2xl text-gray-600">
                {product.subtitle ||
                  "Lorem Ipsum Dolor Sit Amet Consectetur. Nunc Justo Nulla Eget Ac Tellus."}
              </p>
            </div>
          </div>
        </div>
      </div>

      {/* Dynamic Option Selectors - Full Width */}
      <div className="theme-selector-section">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="flex items-center gap-4">
            {/*<h2 className="text-2xl font-bold text-white whitespace-nowrap">*/}
            {/*  {t('choosedOptions')}*/}
            {/*</h2>*/}

            <div className="flex items-center gap-4">
              {Object.entries(availableOptions)
                .filter(([optionTitle]) => allowedOptions.includes(optionTitle))
                .map(([optionTitle, values]) => (
                  <div key={optionTitle} className="flex items-center gap-2">
                    {/*<label className="font-medium capitalize text-white">*/}
                    {/*  {optionTitle}:*/}
                    {/*</label>*/}

                    <ToggleSwitcher
                      options={values.map((value) => ({
                        label: value,
                        value: value,
                      }))}
                      selectedValue={selectedOptions[optionTitle] || ""}
                      onChange={(value) =>
                        handleOptionChange(optionTitle, value)
                      }
                      optionClassName="w-[130px] h-[48px]"
                    ></ToggleSwitcher>
                  </div>
                ))}
            </div>
          </div>
        </div>
      </div>

      {/* Price chart */}
      <div className="pt-8">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="w-full h-auto border border-gray-500 rounded-[20px] theme-card place-items-center bg-amber-50">
            {activeVariant && (
              <PriceChart
                isPdp
                variant={activeVariant}
                priceHistoryBuckets={
                  priceHistoryBuckets[activeVariant.id] ?? []
                }
              />
            )}
          </div>
        </div>
      </div>

      {/* Main Content Section */}
      <div className="pt-5 pb-8">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <GamingProductForm
            variant={activeVariant}
            product={product}
            region={region}
            variantId={variantId}
          />
        </div>
      </div>

      {/* Delivery Time Frame And Description*/}
      {/* Translation needed */}
      <div className="pb-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 grid grid-rows-1 lg:grid-cols-[7fr_5fr] gap-5">
          <div className="p-5">
            <h2 className="text-3xl font-bold text-white mb-8">
              Delivery time
            </h2>

            <p className="pb-4">
              Your {activeVariant?.title || product.title} are expected to be
              sent to your account within the following estimated time.
            </p>

            {/* Table*/}
            <div className="flex text-center delivery-time-table">
              <div className="border-r border-[black] flex-1">
                <div className="p-1 font-bold">Amount</div>
                {Object.keys(deliveryTime).map((amount, index) => (
                  <div key={index} className="border-t border-[black] p-1">
                    {amount}
                  </div>
                ))}
              </div>
              <div className="flex-1">
                <div className="p-1 font-bold">Delivery time frame</div>
                {Object.values(deliveryTime).map((amount, index) => (
                  <div key={index} className="border-t border-[black] p-1">
                    {amount}
                  </div>
                ))}
              </div>
            </div>
          </div>

          <div className="p-5">
            <h2 className="text-3xl font-bold text-white mb-8">
              {t("description")}
            </h2>

            <div className="prose prose-invert max-w-none">
              <div className="text-gray-300 space-y-4">
                {product.description ? (
                  <div
                    className="text-[black]"
                    dangerouslySetInnerHTML={{ __html: product.description }}
                  />
                ) : (
                  <p className="text-[black]">{t("noDescriptionAvailable")}</p>
                )}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default GamingProductTemplate
