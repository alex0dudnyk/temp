"use client"

import { getProductsById } from "@/lib/data/products"
import { listCollections } from "@/lib/data/collections"
import { HttpTypes } from "@medusajs/types"
import { useEffect, useState } from "react"
import CollectionSwitcher from "../collection-switcher"
import ProductCard from "../product-card"
import ServerFactionSelector from "../server-faction-selector"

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
  const [selectedCollectionId, setSelectedCollectionId] = useState(initialCollectionId)
  const [products, setProducts] = useState(initialProducts)
  const [loading, setLoading] = useState(false)

  useEffect(() => {
    const loadProducts = async () => {
      if (!selectedCollectionId || selectedCollectionId === initialCollectionId) {
        setProducts(initialProducts)
        return
      }

      try {
        setLoading(true)
        
        const { collections: collectionsData } = await listCollections({
          limit: "100",
          fields: "*products",
        })

        const selectedCollection = collectionsData.find(c => c.id === selectedCollectionId)
        if (!selectedCollection?.products?.length) {
          setProducts([])
          return
        }

        const productIds = selectedCollection.products
          .slice(0, 1) // Show only first product for the main card
          .map((p) => p.id!)

        const productsData = await getProductsById({
          ids: productIds,
          regionId: region.id,
        })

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

  const handleCollectionChange = (collectionId: string) => {
    setSelectedCollectionId(collectionId)
  }

  return (
    <>
      <CollectionSwitcher
        collections={collections}
        selectedCollectionId={selectedCollectionId}
        onCollectionChange={handleCollectionChange}
      />
      
      <ServerFactionSelector />
      
      <div className="py-8 bg-gray-900">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {loading ? (
            <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
              <div className="text-white text-center">Loading products...</div>
            </div>
          ) : products.length > 0 ? (
            <ProductCard product={products[0]} region={region} />
          ) : (
            <div className="bg-gray-600/30 rounded-xl p-8 border border-gray-500">
              <div className="text-white text-center">No products available for this collection</div>
            </div>
          )}
        </div>
      </div>
    </>
  )
}
