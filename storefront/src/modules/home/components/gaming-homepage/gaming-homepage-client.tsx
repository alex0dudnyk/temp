"use client"

import { useTheme } from "@/lib/context/theme-context"
import { listCollections } from "@/lib/data/collections"
import { getPriceHistoryByVariantIds } from "@/lib/data/price-history"
import { getProductsById } from "@/lib/data/products"
import { VariantPriceHistory } from "@/types/price-history"
import { HttpTypes } from "@medusajs/types"
import { useCallback, useEffect, useState } from "react"
// import CollectionSwitcher from "../collection-switcher"
import DynamicOptionSelector from "../dynamic-option-selector"
import ProductCard from "../product-card"

const allowedOptions: string[] = ["Platform"]

interface GamingHomepageClientProps {
  collections: HttpTypes.StoreCollection[]
  region: HttpTypes.StoreRegion
}

export default function GamingHomepageClient({
  collections,
  region,
}: GamingHomepageClientProps) {
  const { theme, getThemeByCollection } = useTheme() || {
    theme: null,
    getThemeByCollection: () => null as any,
  }
  const [selectedCollectionId, setSelectedCollectionId] = useState<
    string | null
  >(null)
  const [products, setProducts] = useState<HttpTypes.StoreProduct[]>([])
  const [loading, setLoading] = useState(false)
  const [variantPriceHistory, setVariantPriceHistory] = useState<
    Record<string, any[][]>
  >({})

  const [filteredProducts, setFilteredProducts] = useState<
    HttpTypes.StoreProduct[]
  >([])
  const [availableOptions, setAvailableOptions] = useState<
    Record<string, string[]>
  >({})
  const [selectedOptions, setSelectedOptions] = useState<
    Record<string, string | undefined>
  >({})

  useEffect(() => {
    if (theme !== null && collections.length > 0 && !selectedCollectionId) {
      const matchingCollection = collections.find((collection) => {
        const collectionTheme = getThemeByCollection(collection.title)
        return collectionTheme === theme
      })

      if (matchingCollection) {
        setSelectedCollectionId(matchingCollection.id)
      } else {
        // Fallback to first collection if no match
        setSelectedCollectionId(collections[0].id)
      }
    }
  }, [theme, collections, selectedCollectionId, getThemeByCollection])

  useEffect(() => {
    const loadProducts = async () => {
      if (!selectedCollectionId) return

      try {
        setLoading(true)

        const { collections: collectionsData } = await listCollections({
          limit: "100",
          fields: "*products",
        })

        const selectedCollection = collectionsData.find(
          (c) => c.id === selectedCollectionId
        )
        if (!selectedCollection?.products?.length) {
          setProducts([])
          setFilteredProducts([])
          return
        }

        const productIds = selectedCollection.products.map((p) => p.id!)

        const productsData = await getProductsById({
          ids: productIds,
          regionId: region.id,
        })

        const allProductsOptions = getAllProductsOptions(productsData)
        setAvailableOptions(allProductsOptions)
        setSelectedOptions({})

        setProducts(productsData || [])
        setFilteredProducts(productsData || [])
      } catch (error) {
        console.error("Error loading products:", error)
        setProducts([])
        setFilteredProducts([])
      } finally {
        setLoading(false)
      }
    }

    loadProducts()
  }, [selectedCollectionId, region.id])

  useEffect(() => {
    const allVariants = products.flatMap((product) => {
      return (product.variants || []).map((variant) => ({
        product,
        variant,
      }))
    })

    const filteredVariants = allVariants.filter(({ variant }) => {
      const hasSelectedFilters = Object.values(selectedOptions).some(
        (value) => value !== undefined
      )
      if (!hasSelectedFilters) {
        return true
      }

      const variantOptions = variant?.options || []

      return variantOptions.every((option) => {
        const optionTitle = option.option?.title?.trim()
        if (!optionTitle) return true

        const selectedValue = selectedOptions[optionTitle as string]

        if (!selectedValue) {
          return true
        }

        return option.value === selectedValue
      })
    })

    const productMap = new Map<string, HttpTypes.StoreProduct>()

    filteredVariants.forEach(({ product, variant }) => {
      if (!productMap.has(product.id)) {
        productMap.set(product.id, {
          ...product,
          variants: [],
        })
      }
      productMap.get(product.id)!.variants!.push(variant)
    })

    const filteredProductsArray = Array.from(productMap.values())
    console.log(
      "Filtered products:",
      filteredProductsArray.length,
      "Selected options:",
      selectedOptions
    )
    setFilteredProducts(filteredProductsArray)

    // Fetch price histories for the variants we will render
    const variantIdsToFetch = filteredVariants
      .map((v) => v.variant.id!)
      .filter(Boolean)
    if (variantIdsToFetch.length) {
      getPriceHistoryByVariantIds(variantIdsToFetch)
        .then((buckets) =>
          setVariantPriceHistory(
            buckets as Record<string, VariantPriceHistory[][]>
          )
        )
        .catch(() => setVariantPriceHistory({}))
    } else {
      setVariantPriceHistory({})
    }
  }, [selectedOptions, products])

  const handleCollectionChange = (collectionId: string) => {
    setSelectedCollectionId(collectionId)
  }

  const handleOptionChange = (optionTitle: string, value: string) => {
    console.log("Option changed:", optionTitle, value)
    setSelectedOptions((prev) => ({
      ...prev,
      [optionTitle]: value || undefined,
    }))
  }

  const getAllProductsOptions = (products: HttpTypes.StoreProduct[]) => {
    const options: Record<string, Set<string>> = {}

    products.forEach((product) => {
      product.variants?.forEach((variant) => {
        variant.options?.forEach((option) => {
          const optionTitle = option.option?.title?.trim()
          if (!optionTitle) return

          if (!options[optionTitle]) {
            options[optionTitle] = new Set<string>()
          }
          options[optionTitle].add(option.value)
        })
      })
    })

    const uniqueOptions: Record<string, string[]> = {}
    Object.keys(options).forEach((key) => {
      uniqueOptions[key] = Array.from(options[key])
    })

    return uniqueOptions
  }

  const getProductVariants = useCallback(
    (product: HttpTypes.StoreProduct) => {
      const variants = product?.variants || []

      if (variants.length === 0) {
        return []
      }

      const filteredVariants = variants.filter((variant) => {
        const hasSelectedFilters = Object.values(selectedOptions).some(
          (value) => value !== undefined
        )
        if (!hasSelectedFilters) {
          return true
        }

        const variantOptions = variant?.options || []

        return variantOptions.every((option) => {
          const optionTitle = option.option?.title?.trim()
          if (!optionTitle) return true

          const selectedValue = selectedOptions[optionTitle as string]

          if (!selectedValue) {
            return true
          }

          return option.value === selectedValue
        })
      })

      return filteredVariants
    },
    [selectedOptions]
  )

  return (
    <>
      {/*<CollectionSwitcher*/}
      {/*  collections={collections}*/}
      {/*  selectedCollectionId={selectedCollectionId}*/}
      {/*  onCollectionChange={handleCollectionChange}*/}
      {/*/>*/}

      <DynamicOptionSelector
        options={Object.keys(availableOptions)
          .filter((optionTitle) => allowedOptions.includes(optionTitle))
          .map((optionTitle) => {
            const option = {
              title: optionTitle,
              values: availableOptions[optionTitle],
              selectedValue: selectedOptions[optionTitle],
              onChange: (value: string) =>
                handleOptionChange(optionTitle, value),
            }
            return option
          })}
      />
      <div className="pt-5 pb-10 bg-gray-900 theme-product-list">
        <div className="mx-auto max-w-[1300px] px-4 sm:px-6 lg:px-0">
          {loading ? (
            <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
              <div className="text-white text-center">Loading products...</div>
            </div>
          ) : products.length > 0 && filteredProducts.length > 0 ? (
            <div className="flex flex-col gap-6">
              {filteredProducts.map((product) => {
                const variants = getProductVariants(product)
                return variants.map((variant, index) => (
                  <ProductCard
                    key={`${product.id}-${variant.id}-${index}`}
                    product={product}
                    region={region}
                    variant={variant}
                    priceHistoryBuckets={variantPriceHistory[variant.id!]}
                  />
                ))
              })}
            </div>
          ) : (
            <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
              <div className="text-white text-center">
                No products available for this collection
              </div>
            </div>
          )}
        </div>
      </div>
    </>
  )
}
