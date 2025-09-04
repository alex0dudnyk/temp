import { listCollections } from "@/lib/data/collections"
import { getRegion } from "@/lib/data/regions"
import ProductRail from "@/modules/home/components/featured-products/product-rail"

export default async function FeaturedProducts({
  countryCode,
}: {
  countryCode: string
}) {
  try {
    const { collections } = await listCollections({
      limit: "3",
      fields: "*products",
    })
    const region = await getRegion(countryCode)

    if (!collections || !region) {
      return null
    }

    return (
      <ul className="flex flex-col gap-x-6 bg-gray-600/30">
        {collections.map((collection) => (
          <li key={collection.id}>
            <ProductRail collection={collection} region={region} />
          </li>
        ))}
      </ul>
    )
  } catch (error) {
    console.warn("Could not load featured products:", error)
    return (
      <div className="flex flex-col gap-x-6 bg-gray-600/30 p-8 text-center">
        <p className="text-gray-500">Featured products currently unavailable</p>
        <p className="text-sm text-gray-400">Please check back later</p>
      </div>
    )
  }
}
