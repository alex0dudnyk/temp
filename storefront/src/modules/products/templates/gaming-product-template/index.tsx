import { HttpTypes } from "@medusajs/types"
import { notFound } from "next/navigation"
import React from "react"
import GamingProductInfo from "./gaming-product-info"
import GamingProductActions from "./gaming-product-actions"
import GamingProductDescription from "./gaming-product-description"
import { QuantityProvider } from "./quantity-context"

type GamingProductTemplateProps = {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  countryCode: string
}

const GamingProductTemplate: React.FC<GamingProductTemplateProps> = ({
  product,
  region,
  countryCode,
}) => {
  if (!product || !product.id) {
    return notFound()
  }

  return (
    <div className="min-h-screen">
      {/* Hero Section */}
      <div className="py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="text-center">
            <h1 className="text-4xl sm:text-5xl lg:text-6xl font-bold text-white mb-6">
              {product.title}
            </h1>
            <p className="text-lg text-gray-300 max-w-2xl mx-auto">
              {product.subtitle || "Lorem Ipsum Dolor Sit Amet Consectetur. Nunc Justo Nulla Eget Ac Tellus."}
            </p>
            {/* Golden coin icon */}
            <div className="mt-8 flex justify-center">
              <div className="w-24 h-24 bg-gradient-to-br from-yellow-400 to-yellow-600 rounded-full flex items-center justify-center shadow-2xl">
                <span className="text-4xl">🪙</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Server and Faction Selectors */}
      <div className="py-8">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="flex flex-col sm:flex-row items-center justify-center gap-4 mb-4">
            <div className="flex items-center gap-2">
              <label className="text-gray-300 font-medium">Server:</label>
              <select className="bg-gray-600/50 text-white border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500">
                <option value="eu-howling-fjord">EU - Howling Fjord</option>
                <option value="eu-stormrage">EU - Stormrage</option>
                <option value="eu-silvermoon">EU - Silvermoon</option>
                <option value="us-tichondrius">US - Tichondrius</option>
                <option value="us-stormrage">US - Stormrage</option>
                <option value="us-area-52">US - Area 52</option>
              </select>
            </div>
            
            <div className="flex items-center gap-2">
              <label className="text-gray-300 font-medium">Faction:</label>
              <select className="bg-gray-600/50 text-white border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500">
                <option value="alliance">Alliance</option>
                <option value="horde">Horde</option>
              </select>
            </div>
            
            <div className="text-gray-400 text-sm">
              Estimated Delivery Time: 2-4 hours
            </div>
          </div>
        </div>
      </div>

      {/* Product Cards Section */}
      <div className="py-8">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <QuantityProvider>
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
              {/* Price and Quantity Card */}
              <GamingProductInfo product={product} region={region} />
              
              {/* Buy Card */}
              <GamingProductActions product={product} region={region} />
            </div>
          </QuantityProvider>
        </div>
      </div>

      {/* Description Section */}
      <GamingProductDescription product={product} />
    </div>
  )
}

export default GamingProductTemplate
