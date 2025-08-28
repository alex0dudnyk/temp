import { getProductsById } from "@/lib/data/products"
import { getRegion } from "@/lib/data/regions"
import { listCollections } from "@/lib/data/collections"
import ProductPreview from "@/modules/products/components/product-preview"
import { HttpTypes } from "@medusajs/types"
import Link from "next/link"

export default async function ProductList({
  countryCode,
  limit = 8,
}: {
  countryCode: string
  limit?: number
}) {
  try {
    const region = await getRegion(countryCode)
    if (!region) return null

    const { collections } = await listCollections({
      limit: "1",
      fields: `*products`,
    })

    if (!collections?.[0]?.products?.length) return null

    const productIds = collections[0].products
      .slice(0, limit)
      .map((p) => p.id!)

    const products = await getProductsById({
      ids: productIds,
      regionId: region.id,
    })

    if (!products?.length) return null

    return (
      <div className="py-16 bg-gray-50 border-t border-gray-100">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="text-center mb-12">
            <h2 className="text-3xl font-bold text-gray-900 sm:text-4xl mb-3">
              Our Products
            </h2>
            <p className="text-lg text-gray-600 max-w-2xl mx-auto">
              Discover our carefully curated selection of premium products
            </p>
          </div>
          <ul className="grid grid-cols-1 gap-x-6 gap-y-12 sm:grid-cols-2 lg:grid-cols-4 xl:gap-x-8">
            {products.map((product: HttpTypes.StoreProduct) => (
              <li key={product.id} className="group">
                <div className="h-full flex flex-col bg-white rounded-xl shadow-sm hover:shadow-md transition-shadow duration-200 overflow-hidden border border-gray-100">
                  <ProductPreview product={product} region={region} />
                </div>
              </li>
            ))}
          </ul>
          <div className="mt-12 text-center">
            <Link
              href="/collections/all"
              className="inline-flex items-center px-6 py-3 border border-transparent text-base font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700 transition-colors duration-200"
            >
              View All Products
            </Link>
          </div>
        </div>
      </div>
    )
  } catch (error) {
    console.warn("Could not load products:", error)
    return null
  }
}
