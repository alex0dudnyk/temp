"use client"

import { useState } from "react"
import { listCollections } from "@/lib/data/collections"
import { getRegion } from "@/lib/data/regions"
import { listProducts } from "@/lib/data/products"
import { HttpTypes } from "@medusajs/types"
import { useEffect } from "react"

interface GamingHomeProps {
  countryCode: string
}

export default function GamingHome({ countryCode }: GamingHomeProps) {
  const [selectedCollection, setSelectedCollection] = useState<string>("")
  const [selectedPlatform, setSelectedPlatform] = useState<string>("ps4-ps5")
  const [collections, setCollections] = useState<HttpTypes.StoreCollection[]>([])
  const [products, setProducts] = useState<HttpTypes.StoreProduct[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const loadData = async () => {
      try {
        setLoading(true)
        
        // Завантажуємо колекції
        const { collections: fetchedCollections } = await listCollections({
          limit: "10",
          fields: "*products",
        })
        
        setCollections(fetchedCollections || [])
        
        // Встановлюємо першу колекцію як вибрану, якщо ще не вибрано
        if (fetchedCollections?.length > 0 && !selectedCollection) {
          const firstCollection = fetchedCollections[0]
          setSelectedCollection(firstCollection.handle || firstCollection.title?.toLowerCase() || "")
        }
        
        // Завантажуємо продукти для вибраної колекції
        if (fetchedCollections?.length > 0 && selectedCollection) {
          const collection = fetchedCollections.find(c => 
            c.handle?.toLowerCase().includes(selectedCollection) ||
            c.title?.toLowerCase().includes(selectedCollection)
          )
          
          if (collection) {
            const region = await getRegion(countryCode)
            if (region) {
              const { response } = await listProducts({
                pageParam: 1,
                queryParams: {
                  collection_id: [collection.id],
                  limit: 8,
                },
                countryCode,
              })
              setProducts(response.products || [])
            }
          }
        }
      } catch (error) {
        console.error("Error loading data:", error)
      } finally {
        setLoading(false)
      }
    }

    loadData()
  }, [countryCode, selectedCollection])

  const handleCollectionChange = (collection: string) => {
    setSelectedCollection(collection)
  }

  const handlePlatformChange = (platform: string) => {
    setSelectedPlatform(platform)
  }

  if (loading) {
    return (
      <div className="gaming-gradient min-h-screen">
        <div className="flex items-center justify-center min-h-screen">
          <div className="animate-spin rounded-full h-32 w-32 border-b-2 border-green-400"></div>
        </div>
      </div>
    )
  }

  return (
    <div className="gaming-gradient min-h-screen">
      {/* Hero Section */}
      <section className="relative min-h-screen flex items-center">
        {/* Background Image */}
                 <div 
           className="absolute inset-0 bg-cover bg-center bg-no-repeat opacity-40 transition-all duration-500"
           style={{
             backgroundImage: selectedCollection.includes("fifa") 
               ? "url('/fifa.svg')"
               : selectedCollection.includes("wow") 
               ? "url('/wow.svg')"
               : "url('/fifa.svg')" // default background
           }}
         />
        
                 <div className="max-w-7xl mx-auto px-6 relative z-20">
           <div className="flex justify-start">
             {/* Left Content */}
             <div className="text-white space-y-8 animate-fade-in max-w-2xl">
               <div className="flex items-center space-x-4 mb-6">
                 <div className="w-20 h-20 rounded-lg overflow-hidden bg-gradient-to-br from-yellow-400 to-orange-500 flex items-center justify-center shadow-2xl">
                   <img 
                     src={selectedCollection.includes("fifa") ? "/logo_fifa.jpg" : "/logo_wow.jpg"}
                     alt={selectedCollection.includes("fifa") ? "FIFA Logo" : "WoW Logo"}
                     className="w-full h-full object-cover"
                   />
                 </div>
                 <h1 className="text-6xl font-bold gaming-text-gradient">
                   {collections.find(c => 
                     (c.handle || c.title?.toLowerCase() || "") === selectedCollection
                   )?.title || "Gaming Collection"}
                 </h1>
               </div>
               
               <p className="text-xl text-gray-300 leading-relaxed text-left">
                 {collections.find(c => 
                   (c.handle || c.title?.toLowerCase() || "") === selectedCollection
                 )?.title || "Discover amazing gaming content and items for your favorite games."}
               </p>
               
               <button className="gaming-button w-fit">
                 More →
               </button>
             </div>
           </div>
         </div>
      </section>

                    {/* What Are You Looking For Section */}
       <section className="py-20">
         <div className="max-w-7xl mx-auto px-6">
           <h2 className="text-4xl font-bold text-white text-left mb-16 animate-fade-in">
             What Are You Looking For?
           </h2>
          
                     {/* Collections */}
                     <div className="inline-flex overflow-hidden p-1 rounded-full">
  {collections.map((collection, index) => {
    const isSelected =
      selectedCollection ===
      (collection.handle || collection.title?.toLowerCase() || "");
    
    const total = collections.length;
    const isFirst = index === 0;
    const isLast = index === total - 1;

    return (
      <button
        key={collection.id}
        onClick={() =>
          handleCollectionChange(
            collection.handle || collection.title?.toLowerCase() || ""
          )
        }
        className={`relative px-6 py-3 font-semibold text-sm transition-all duration-300 focus:outline-none
          ${isSelected 
            ? "bg-gradient-to-r from-[#00D05D] to-[#1A1A1A] text-white border-[1px] border-[#00D05D] rounded-[15px] shadow-md" 
            : "bg-[rgba(0, 208, 93, 0.1)] text-white border-[1px] border-[rgba(255, 255, 255, 0.1)] rounded-[15px] hover:bg-[rgba(0, 208, 93, 0.2)]"
          }
          ${isFirst ? 'rounded-l-full' : ''}
          ${isLast ? 'rounded-r-full' : ''}
          ${!isFirst && !isLast ? 'rounded-none' : ''}
        `}
      >
        {collection.title}
      </button>
    );
  })}
</div>








          
          {/* Product Types */}
          <div className="flex flex-wrap justify-start gap-6">
            <button className="px-8 py-4 rounded-full font-semibold bg-gradient-to-r from-yellow-400 to-orange-500 text-white shadow-lg hover:shadow-xl transition-all duration-300 transform hover:scale-105">
              <span className="flex items-center space-x-2">
                <span>🪙</span>
                <span>Coins</span>
              </span>
            </button>
            <button className="gaming-button-secondary">
              <span className="flex items-center space-x-2">
                <span>⚔️</span>
                <span>Items</span>
              </span>
            </button>
            <button className="gaming-button-secondary">
              <span className="flex items-center space-x-2">
                <span>👕</span>
                <span>Merch</span>
              </span>
            </button>
          </div>
        </div>
      </section>

                    {/* Select Platform Section */}
       <section className="py-20">
         <div className="max-w-7xl mx-auto px-6">
           <h2 className="text-4xl font-bold text-white text-left mb-16 animate-fade-in">
             Select Platform
           </h2>
          
          <div className="flex flex-col lg:flex-row items-start justify-between gap-8">
            {/* Platform Selection */}
            <div className="flex flex-wrap justify-start gap-4">
              <button
                onClick={() => handlePlatformChange("ps4-ps5")}
                className={`px-8 py-4 rounded-full font-semibold transition-all duration-300 ${
                  selectedPlatform === "ps4-ps5"
                    ? "gaming-button gaming-shadow"
                    : "gaming-button-secondary"
                }`}
              >
                PS4 / PS5
              </button>
              <button
                onClick={() => handlePlatformChange("xbox")}
                className={`px-8 py-4 rounded-full font-semibold transition-all duration-300 ${
                  selectedPlatform === "xbox"
                    ? "gaming-button gaming-shadow"
                    : "gaming-button-secondary"
                }`}
              >
                XBOX
              </button>
              <button
                onClick={() => handlePlatformChange("pc")}
                className={`px-8 py-4 rounded-full font-semibold transition-all duration-300 ${
                  selectedPlatform === "pc"
                    ? "gaming-button gaming-shadow"
                    : "gaming-button-secondary"
                }`}
              >
                PC
              </button>
            </div>
            
            {/* Delivery Time */}
            <div className="text-center lg:text-right">
              <p className="text-2xl font-semibold text-green-400">
                Estimated Delivery Time: 2-4 hours
              </p>
            </div>
          </div>
        </div>
      </section>

                    {/* Products Section */}
       <section className="py-20">
         <div className="max-w-7xl mx-auto px-6">
           <div className="grid grid-cols-1 lg:grid-cols-2 gap-12">
            {/* Left Card - Coins Purchase */}
            <div className="gaming-card p-8 animate-fade-in">
              <div className="flex items-center space-x-4 mb-6">
                <div className="w-16 h-16 bg-gradient-to-br from-yellow-400 to-orange-500 rounded-full flex items-center justify-center">
                  <span className="text-2xl">🪙</span>
                </div>
                <div>
                  <h3 className="text-2xl font-bold text-white">Coins</h3>
                  <p className="text-green-400">Estimated Delivery Time: 2-4 hours</p>
                </div>
              </div>
              
              <div className="space-y-6">
                <div className="bg-gray-700 rounded-lg p-4">
                  <div className="flex justify-between items-center mb-2">
                    <span className="text-gray-300">1000K Coins</span>
                    <span className="text-3xl font-bold text-green-400">4.58 $</span>
                  </div>
                  <div className="w-full bg-gray-600 rounded-full h-2">
                    <div className="bg-green-500 h-2 rounded-full" style={{ width: '60%' }}></div>
                  </div>
                  <div className="flex justify-between text-sm text-gray-400 mt-2">
                    <span>Min Qty: 50K</span>
                    <span>In Stock: 8M</span>
                  </div>
                </div>
                
                <div>
                  <p className="text-gray-300 mb-3">Popular Amounts:</p>
                  <div className="flex flex-wrap gap-2">
                    {["300K", "700K", "1M", "5M"].map((amount) => (
                      <button
                        key={amount}
                        className="px-4 py-2 bg-gray-700 hover:bg-green-500 hover:text-white text-gray-300 rounded-lg transition-all duration-300"
                      >
                        {amount}
                      </button>
                    ))}
                  </div>
                </div>
                
                <button className="w-full gaming-button">
                  More
                </button>
              </div>
            </div>
            
            {/* Right Card - Price Trend */}
            <div className="gaming-card p-8 animate-fade-in">
              <div className="mb-6">
                <h3 className="text-2xl font-bold text-white mb-2">
                  4,58 $ - 1000K Coins
                </h3>
                <p className="text-red-400 text-lg">12% ↓</p>
                <p className="text-gray-400">Price today</p>
              </div>
              
              {/* Price Chart Placeholder */}
              <div className="bg-gray-700 rounded-lg p-6 h-64 flex items-center justify-center">
                <div className="text-center">
                  <div className="w-32 h-32 border-4 border-green-500 rounded-full flex items-center justify-center mb-4">
                    <span className="text-4xl text-green-400">📈</span>
                  </div>
                  <p className="text-gray-300">Price Chart</p>
                  <p className="text-sm text-gray-500">24h price fluctuation</p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>
    </div>
  )
}
