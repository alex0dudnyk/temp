import { getProductsById } from "@/lib/data/products"
import { getRegion } from "@/lib/data/regions"
import { listCollections } from "@/lib/data/collections"
import { HttpTypes } from "@medusajs/types"
import GamingHomepageClient from "./gaming-homepage-client"
import Hero from "../hero"

interface GamingHomepageProps {
  countryCode: string
}

export default async function GamingHomepage({ countryCode }: GamingHomepageProps) {
  try {
    // Load region
    const region = await getRegion(countryCode)
    if (!region) {
      return (
        <div className="min-h-screen flex items-center justify-center">
          <div className="text-white text-xl">Region not found</div>
        </div>
      )
    }

    // Load collections
    const { collections } = await listCollections({
      limit: "100",
      fields: "*products",
    })

    if (!collections?.length) {
      return (
        <div className="min-h-screen flex items-center justify-center">
          <div className="text-white text-xl">No collections found</div>
        </div>
      )
    }

    return (
      <div className="min-h-screen">
        <Hero />
        
        <GamingHomepageClient
          collections={collections}
          region={region}
        />
      </div>
    )
  } catch (error) {
    console.error("Error loading data:", error)
    return (
      <div className="min-h-screen bg-gray-900 flex items-center justify-center">
        <div className="text-white text-xl">Error loading data</div>
      </div>
    )
  }
}
