"use client"

import { useTheme } from "@/lib/context/theme-context"
import { listCollections } from "@/lib/data/collections"
import { getPriceHistoryByVariantIds } from "@/lib/data/price-history"
import { getProductsById } from "@/lib/data/products"
import {
  getNonVisibleProductIdsByIds,
  getNonVisibleVariantIdsByIds,
  getOutOfStockProductIdsByIds,
  getOutOfStockVariantIdsByIds,
} from "@/lib/data/vendor"
import { VariantPriceHistory } from "@/types/price-history"
import { HttpTypes } from "@medusajs/types"
import { useCallback, useEffect, useState } from "react"
// import CollectionSwitcher from "../collection-switcher"
import DynamicOptionSelector from "../dynamic-option-selector"
import ProductCard from "../product-card"
import SkeletonProductCard from "@/modules/skeletons/components/skeleton-product-card"
import SkeletonDynamicOptionSelector from "@/modules/skeletons/components/skeleton-dynamic-option-selector"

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
  const [loading, setLoading] = useState(true)
  const [timeoutReached, setTimeoutReached] = useState(false)
  // Separate loading flag for product cards (changes on every filter/fetch)
  const [loadingProducts, setLoadingProducts] = useState(true)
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
        // hardcoded fifa collection id
        const fifaCollection = collections.find((c) =>
          c.title.toLowerCase().includes("fc")
        )
        fifaCollection && setSelectedCollectionId(fifaCollection.id)
      }
    }
  }, [theme, collections, selectedCollectionId, getThemeByCollection])

  useEffect(() => {
    const loadProducts = async () => {
      if (!selectedCollectionId) return

      try {
        setLoading(true)
        setLoadingProducts(true)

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

        let productsData = await getProductsById({
          ids: productIds,
          regionId: region.id,
        })

        // Fetch vendor visibility and out-of-stock flags and apply them
        try {
          const [nonVisibleIds, oosIds] = await Promise.all([
            getNonVisibleProductIdsByIds(productIds),
            getOutOfStockProductIdsByIds(productIds),
          ])

          if (Array.isArray(nonVisibleIds) && nonVisibleIds.length) {
            productsData = (productsData || []).filter(
              (p) => !nonVisibleIds.includes(p.id!)
            )
          }

          if (Array.isArray(oosIds) && oosIds.length) {
            productsData = (productsData || []).map((p) =>
              oosIds.includes(p.id!)
                ? {
                    ...p,
                    variants: (p.variants || []).map((v) => ({
                      ...v,
                      inventory_quantity: 0,
                    })),
                  }
                : p
            )
          }
        } catch (_) {
          // Silently ignore vendor flag errors; show products as-is
        }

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
        setLoadingProducts(false)
      }
    }

    loadProducts()
  }, [selectedCollectionId, region.id])

  useEffect(() => {
    if (loading) {
      setTimeoutReached(false)
      const timer = setTimeout(() => setTimeoutReached(true), 2000)
      return () => clearTimeout(timer)
    }
  }, [loading])

  // Handle timeout for product loading separately
  useEffect(() => {
    if (loadingProducts) {
      setTimeoutReached(false)
      const timer = setTimeout(() => setTimeoutReached(true), 2000)
      return () => clearTimeout(timer)
    }
  }, [loadingProducts])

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

    ;(async () => {
      const variantIds = filteredVariants
        .map((v) => v.variant.id!)
        .filter(Boolean)
      if (!variantIds.length) {
        setFilteredProducts(buildFilteredProducts(filteredVariants))
        setLoadingProducts(false)
        return
      }

      try {
        const [nonVisibleVariantIds, oosVariantIds] = await Promise.all([
          getNonVisibleVariantIdsByIds(variantIds),
          getOutOfStockVariantIdsByIds(variantIds),
        ])

        const visibleAndAdjusted = filteredVariants
          .filter(({ variant }) => !nonVisibleVariantIds.includes(variant.id!))
          .map(({ product, variant }) => ({
            product,
            variant: oosVariantIds.includes(variant.id!)
              ? { ...variant, inventory_quantity: 0 }
              : variant,
          }))

        setFilteredProducts(buildFilteredProducts(visibleAndAdjusted))
        setLoadingProducts(false)
      } catch {
        setFilteredProducts(buildFilteredProducts(filteredVariants))
        setLoadingProducts(false)
      }
    })()

    function buildFilteredProducts(
      entries: {
        product: HttpTypes.StoreProduct
        variant: HttpTypes.StoreProductVariant
      }[]
    ) {
      const productMap = new Map<string, HttpTypes.StoreProduct>()
      entries.forEach(({ product, variant }) => {
        if (!productMap.has(product.id)) {
          productMap.set(product.id, { ...product, variants: [] })
        }
        productMap.get(product.id)!.variants!.push(variant)
      })

      const result = Array.from(productMap.values())
      const ids = entries.map((e) => e.variant.id!).filter(Boolean)
      if (ids.length) {
        getPriceHistoryByVariantIds(ids)
          .then((buckets) =>
            setVariantPriceHistory(
              buckets as Record<string, VariantPriceHistory[][]>
            )
          )
          .catch(() => setVariantPriceHistory({}))
      } else {
        setVariantPriceHistory({})
      }

      return result
    }
  }, [selectedOptions, products])

  const handleCollectionChange = (collectionId: string) => {
    setSelectedCollectionId(collectionId)
  }

  const handleOptionChange = (optionTitle: string, value: string) => {
    console.log("Option changed:", optionTitle, value)
    // Trigger product loading skeleton while filtering updates
    setLoadingProducts(true)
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

      {/* Either show skeleton or selector */}
      {loading && !timeoutReached ? (
        <SkeletonDynamicOptionSelector />
      ) : (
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
      )}

      <div className="pt-5 pb-10 bg-gray-900 theme-product-list">
        <div className="mx-auto max-w-[1300px] px-4 sm:px-6 lg:px-0">
          {loadingProducts && !timeoutReached ? (
            <div className="flex flex-col gap-6">
              {Array.from({ length: 2 }).map((_, idx) => (
                <SkeletonProductCard key={idx} />
              ))}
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
