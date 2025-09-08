"use client"

import { HttpTypes } from "@medusajs/types"
import { useState } from "react"
import { useTheme } from "@/lib/context/theme-context"

interface CollectionSwitcherProps {
  collections: HttpTypes.StoreCollection[]
  selectedCollectionId?: string
  onCollectionChange: (collectionId: string) => void
}

export default function CollectionSwitcher({
  collections,
  selectedCollectionId,
  onCollectionChange,
}: CollectionSwitcherProps) {
  const [selectedId, setSelectedId] = useState(selectedCollectionId || collections[0]?.id)
  const { setTheme, getThemeByCollection } = useTheme()

  const handleCollectionSelect = (collectionId: string) => {
    setSelectedId(collectionId)
    
    // Find the selected collection and change theme accordingly
    const selectedCollection = collections.find(c => c.id === collectionId)
    if (selectedCollection) {
      const newTheme = getThemeByCollection(selectedCollection.title)
      setTheme(newTheme)
    }
    
    onCollectionChange(collectionId)
  }

  const getCollectionIcon = (title: string) => {
    const lowerTitle = title.toLowerCase()
    if (lowerTitle.includes('wow') || lowerTitle.includes('world of warcraft')) {
      return '⚔️'
    }
    if (lowerTitle.includes('fifa')) {
      return '⚽'
    }
    if (lowerTitle.includes('gold')) {
      return '🪙'
    }
    if (lowerTitle.includes('item')) {
      return '⚔️'
    }
    if (lowerTitle.includes('merch')) {
      return '👕'
    }
    return '🎮'
  }

  return (
    <div className="py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="text-center mb-12">
          <h2 className="text-3xl font-bold sm:text-4xl mb-3">
            What are you interested in?
          </h2>
        </div>
        
        <div className="flex flex-wrap justify-center gap-4">
          {collections.map((collection) => (
            <button
              key={collection.id}
              onClick={() => handleCollectionSelect(collection.id)}
              className={`
                flex items-center gap-2 px-6 py-3 rounded-full font-medium transition-all duration-200
                ${selectedId === collection.id
                  ? 'bg-blue-600 text-white shadow-lg'
                  : 'bg-gray-600/50 hover:bg-gray-600 border border-gray-500'
                }
              `}
            >
              <span className="text-lg">{getCollectionIcon(collection.title)}</span>
              <span>{collection.title}</span>
            </button>
          ))}
        </div>
      </div>
    </div>
  )
}
