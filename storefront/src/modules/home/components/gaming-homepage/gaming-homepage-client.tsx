"use client"

import { listCollections } from "@/lib/data/collections"
import { getProductsById } from "@/lib/data/products"
import { HttpTypes } from "@medusajs/types"
import { useCallback, useEffect, useState } from "react"
import CollectionSwitcher from "../collection-switcher"
import ProductCard from "../product-card"
import ServerFactionSelector from "../server-faction-selector"
import { useCollectionTheme } from "@/hooks/use-collection-theme"

interface GamingHomepageClientProps {
  collections: HttpTypes.StoreCollection[]
  initialCollectionId: string
  initialProducts: HttpTypes.StoreProduct[]
  region: HttpTypes.StoreRegion
}

export default function GamingHomepageClient({
  collections,
  initialCollectionId,
  initialProducts,
  region,
}: GamingHomepageClientProps) {
  const [selectedCollectionId, setSelectedCollectionId] =
    useState(initialCollectionId)
  const [products, setProducts] = useState(initialProducts)
  const [loading, setLoading] = useState(false)

  const [filteredProducts, setFilteredProducts] = useState(initialProducts)

  const [platforms, setPlatforms] = useState<string[]>([])
  const [servers, setServers] = useState<string[]>([])
  const [factions, setFactions] = useState<string[]>([])

  const [selectedPlatform, setSelectedPlatform] = useState<string | undefined>(
    platforms[0]
  )
  const [selectedServer, setSelectedServer] = useState<string | undefined>(
    servers[0]
  )
  const [selectedFaction, setSelectedFaction] = useState<string | undefined>(
    factions[0]
  )

  // Auto-set theme based on collection
  useCollectionTheme({ collections, selectedCollectionId })

  useEffect(() => {
    const loadProducts = async () => {
      if (
        !selectedCollectionId ||
        selectedCollectionId === initialCollectionId
      ) {
        setProducts(initialProducts)
        return
      }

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
          return
        }

        const productIds = selectedCollection.products.map((p) => p.id!)

        const productsData = await getProductsById({
          ids: productIds,
          regionId: region.id,
        })

        const allProductsOptions = getAllProductsOptions(productsData)
        setPlatforms(allProductsOptions.platform)
        setServers(allProductsOptions.server)
        setFactions(allProductsOptions.faction)

        setSelectedPlatform(allProductsOptions.platform[0])
        setSelectedServer(allProductsOptions.server[0])
        setSelectedFaction(allProductsOptions.faction[0])

        setProducts(productsData || [])
      } catch (error) {
        console.error("Error loading products:", error)
        setProducts([])
      } finally {
        setLoading(false)
      }
    }

    loadProducts()
  }, [selectedCollectionId, region.id, initialCollectionId, initialProducts])

  useEffect(() => {
    const filteredProducts = products.filter((product) => {
      return getProductVariant(product)
    })

    setFilteredProducts(filteredProducts)
  }, [selectedPlatform, selectedServer, selectedFaction, products])

  const handleCollectionChange = (collectionId: string) => {
    setSelectedCollectionId(collectionId)
  }

  const handlePlatformChange = (platform: string) => {
    setSelectedPlatform(platform)
  }

  const handleServerChange = (server: string) => {
    setSelectedServer(server)
  }

  const handleFactionChange = (faction: string) => {
    setSelectedFaction(faction)
  }

  const getAllProductsOptions = (products: HttpTypes.StoreProduct[]) => {
    const options = {
      server: new Set<string>(),
      platform: new Set<string>(),
      faction: new Set<string>(),
    }

    products.forEach((product) => {
      product.variants?.forEach((variant) => {
        variant.options?.forEach((option) => {
          const optionsTitle = option.option?.title
            ? option.option?.title.trim().toLowerCase()
            : null

          if (!optionsTitle) return

          const optionSet = options[optionsTitle as keyof typeof options]

          if (optionSet) {
            optionSet.add(option.value)
          }
        })
      })
    })

    const uniqueOptions = {
      server: Array.from(options.server),
      platform: Array.from(options.platform),
      faction: Array.from(options.faction),
    }

    return uniqueOptions
  }

  const getProductVariant = useCallback(
    (product: HttpTypes.StoreProduct) => {
      const variants = product?.variants || []

      const options = {
        server: selectedServer,
        platform: selectedPlatform,
        faction: selectedFaction,
      }

      if (variants.length === 0) {
        return null
      }

      const filteredVariants = variants.filter((variant) => {
        const variantOptions = variant?.options || []
        if (variantOptions.length < Object.keys(options).length) {
          return false
        }

        return Object.entries(options).every(([optionTitle, value]) => {
          const variantOption = variantOptions.find((option) =>
            option.option?.title
              ? option.option?.title.trim().toLowerCase() === optionTitle
              : false
          )

          if (!variantOption) {
            return false
          }

          return variantOption.value === value
        })
      })

      const res = filteredVariants[0]

      return res
    },
    [selectedServer, selectedPlatform, selectedFaction]
  )

  return (
    <>
      <CollectionSwitcher
        collections={collections}
        selectedCollectionId={selectedCollectionId}
        onCollectionChange={handleCollectionChange}
      />

      <ServerFactionSelector
        platforms={platforms}
        servers={servers}
        factions={factions}
        selectedPlatform={selectedPlatform}
        selectedServer={selectedServer}
        selectedFaction={selectedFaction}
        onServerChange={handleServerChange}
        onFactionChange={handleFactionChange}
        onPlatformChange={handlePlatformChange}
      />
      {filteredProducts.map((product) => (
        <div className="py-8" key={product.id}>
          <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
            {loading ? (
              <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
                <div className="text-center">
                  Loading products...
                </div>
              </div>
            ) : products.length > 0 ? (
              getProductVariant(product) && (
                <ProductCard
                  product={product}
                  region={region}
                  variant={getProductVariant(product)!}
                />
              )
            ) : (
              <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
                <div className="text-center">
                  No products available for this collection
                </div>
              </div>
            )}
          </div>
        </div>
      ))}
    </>
  )
}
