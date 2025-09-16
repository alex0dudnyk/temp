"use client"

import { HttpTypes } from "@medusajs/types"
import { notFound } from "next/navigation"
import React, { useState, useEffect } from "react"
import { useTheme } from "@/lib/context/theme-context"
import { useRouter } from "next/navigation"
import GamingProductActions from "./gaming-product-actions"
import GamingProductInfo from "./gaming-product-info"
import { QuantityProvider } from "./quantity-context"
import { useTranslation } from "@/hooks/use-translation"

type GamingProductTemplateProps = {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  countryCode: string
  variantId: string
  initialQuantity?: number
}

const GamingProductTemplate: React.FC<GamingProductTemplateProps> = ({
  product,
  region,
  countryCode,
  variantId,
  initialQuantity = 1,
}) => {
  const { t } = useTranslation()
  const { theme } = useTheme()
  const router = useRouter()
  const [isClient, setIsClient] = useState(false)
  
  useEffect(() => {
    setIsClient(true)
  }, [])
  
  const currentTheme = isClient ? (theme || 'fc') : 'fc'
  
  const [selectedOptions, setSelectedOptions] = useState<Record<string, string>>({})

  useEffect(() => {
    if (!product || !product.id) return
    const variant = product.variants?.find((variant) => variant.id === variantId)
    if (variant?.options) {
      const options: Record<string, string> = {}
      variant.options.forEach((option) => {
        if (option.option?.title && option.value) {
          options[option.option.title.toLowerCase().trim()] = option.value
        }
      })
      setSelectedOptions(options)
    }
  }, [product, variantId])

  if (!product || !product.id) {
    return notFound()
  }

  const variant = product.variants?.find((variant) => variant.id === variantId)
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
      router.push(`/products/${product.handle}/${matchingVariant.id}?quantity=${initialQuantity}`)
    }
  }

  return (
    <div className="min-h-screen">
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
                    alt={variant?.title || product.title}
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
              <h1 className={`text-2xl sm:text-3xl lg:text-4xl font-bold mb-4 ${
                currentTheme === 'wow' ? 'text-yellow-400' : 'text-green-500'
              }`}>
                {variant?.title || product.title}
              </h1>
              <p className="text-lg text-gray-300 max-w-2xl">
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
            <h2 className="text-2xl font-bold text-white whitespace-nowrap">
              {t('choosedOptions')}
            </h2>

            <div className="flex items-center gap-4">
              {Object.entries(availableOptions).map(([optionTitle, values]) => (
                <div key={optionTitle} className="flex items-center gap-2">
                  <label className="font-medium capitalize text-white">
                    {optionTitle}:
                  </label>
                  <select
                    value={selectedOptions[optionTitle] || ""}
                    onChange={(e) => handleOptionChange(optionTitle, e.target.value)}
                    className="bg-gray-600/50 border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500 min-w-[120px] text-white"
                  >
                    {values.map((value) => (
                      <option key={value} value={value} className="bg-gray-700">
                        {value}
                      </option>
                    ))}
                  </select>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* Main Content Section */}
      <div className="py-8">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <QuantityProvider initialQuantity={initialQuantity}>
            <div className="flex flex-col lg:flex-row gap-8">
              {/* Price and Quantity Card */}
              <div className="flex-1">
                <GamingProductInfo 
                  product={product} 
                  region={region} 
                  variantId={variantId}
                />
              </div>

              {/* Buy Card */}
              <div className="flex-1">
                <GamingProductActions 
                  product={product} 
                  region={region} 
                  variantId={variantId}
                />
              </div>
            </div>
          </QuantityProvider>
        </div>
      </div>

      {/* Description Section - Full Width */}
      <div className="py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <h2 className="text-3xl font-bold text-white mb-8">{t('description')}</h2>
          
          <div className="prose prose-invert max-w-none">
            <div className="text-gray-300 space-y-4">
              {product.description ? (
                <div dangerouslySetInnerHTML={{ __html: product.description }} />
              ) : (
                <p>{t('noDescriptionAvailable')}</p>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default GamingProductTemplate
