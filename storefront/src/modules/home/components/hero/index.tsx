"use client"

import { useTheme } from "@/lib/context/theme-context"

export default function Hero() {
  const { theme } = useTheme()
  
  const currentTheme = theme || 'fc'

  const getCollectionInfo = () => {
    if (currentTheme === 'wow') {
      return {
        title: "World of Warcraft",
        description: "What is WoW Gold? WoW Gold is the main in-game currency, a fundamental part of the World of Warcraft economy. It is essential for a player's progression and success in end-game content. How is WoW Gold Used? Purchasing items: Buy weapons, armor, food, and other valuable items from vendors or the Auction House. Paying for services: Fund repairs to your gear, purchase mounts for faster travel, or acquire crafting materials. Trading: A universal currency for exchanging items and services with other players."
      }
    } else {
      return {
        title: "EA Sports FC",
        description: "How Coins Are Used: Player Purchases: Buy specific players or packs to strengthen your team. Squad Building Challenges (SBCs): Complete SBCs to earn rewards, which often include coins. Consumables: Acquire items like position modifiers or kits. Drafts: Use coins to enter game modes like EA Sports FC Draft."
      }
    }
  }

  const collectionInfo = getCollectionInfo()

  return (
    <div className="relative overflow-hidden">
      {/* Background image based on theme */}
      <div 
        className="absolute inset-0 bg-cover bg-center bg-no-repeat"
        style={{
          backgroundImage: `url(${theme === 'wow' ? '/hero-background-wow.jpg' : '/hero-background-fifa.jpg'})`
        }}
      ></div>
      {/* Overlay for better text readability */}
      <div className="absolute inset-0 bg-black/30"></div>
      
      <div className="relative mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 py-24">
        <div className="flex flex-col lg:flex-row items-center gap-12">
          {/* Left side - Content */}
          <div className="flex-1 text-center lg:text-left">
            <div className="max-w-2xl">
              <h1 className={`text-4xl sm:text-5xl lg:text-6xl font-bold mb-6 ${
                currentTheme === 'wow' ? 'text-yellow-400' : 'text-green-500'
              }`}>
                {collectionInfo.title}
              </h1>
              <p className="text-lg text-gray-300 mb-8 leading-relaxed">
                {collectionInfo.description}
              </p>
            </div>
          </div>
          
          <div className="flex-1 flex justify-center lg:justify-end">
            <div className="relative">
              {theme === 'wow' ? (
                <div className="w-80 h-80 rounded-2xl shadow-2xl overflow-hidden">
                  <img 
                    src="/avatar_wow.jpg" 
                    alt="WOW Demon" 
                    className="w-full h-full object-cover"
                  />
                </div>
              ) : (
                <div className="w-80 h-80 rounded-2xl shadow-2xl overflow-hidden">
                  <img 
                    src="/avatar_fifa.jpg" 
                    alt="FC Player" 
                    className="w-full h-full object-cover"
                  />
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}