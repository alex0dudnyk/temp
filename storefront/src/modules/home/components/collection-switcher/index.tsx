"use client"

import { HttpTypes } from "@medusajs/types"
import { useState, useEffect } from "react"
import { useTheme } from "@/lib/context/theme-context"
import { useTranslation } from "@/hooks/use-translation"

interface CollectionSwitcherProps {
  collections: HttpTypes.StoreCollection[]
  selectedCollectionId: string | null
  onCollectionChange: (collectionId: string) => void
}

export default function CollectionSwitcher({
  collections,
  selectedCollectionId,
  onCollectionChange,
}: CollectionSwitcherProps) {
  const { t } = useTranslation()
  const { setTheme, getThemeByCollection } = useTheme()

  const handleCollectionSelect = (collectionId: string) => {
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
    if (lowerTitle.includes('fc')) {
      return '⚽'
    }
    return '🎮'
  }

  return (
    <div className="py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="mb-5">
          <h2 className="text-3xl font-bold sm:text-4xl mb-3">
            {t('whatAreYouInterestedIn')}
          </h2>
        </div>
        
        <div className="flex overflow-hidden rounded-[20px] bg-[white] w-fit">
          {collections.map((collection) => (
            <button
              key={collection.id}
              onClick={() => handleCollectionSelect(collection.id)}
              className={`
                text-center items-center w-56 py-6 font-medium transition-all duration-100 rounded-[20px]
                ${selectedCollectionId === collection.id
                  ? 'bg-blue-600 text-white shadow-lg'
                  : 'hover:bg-gray-100'
                }
              `}
            >
              <span>{collection.title}</span>
            </button>
          ))}
        </div>
      </div>
    </div>
  )
}
