"use client"

import { useEffect } from 'react'
import { useTheme } from '@/lib/context/theme-context'
import { HttpTypes } from '@medusajs/types'

interface UseCollectionThemeProps {
  collections: HttpTypes.StoreCollection[]
  selectedCollectionId?: string
}

export function useCollectionTheme({ collections, selectedCollectionId }: UseCollectionThemeProps) {
  const { setTheme, getThemeByCollection } = useTheme()

  useEffect(() => {
    if (selectedCollectionId && collections.length > 0) {
      const selectedCollection = collections.find(c => c.id === selectedCollectionId)
      if (selectedCollection) {
        const theme = getThemeByCollection(selectedCollection.title)
        setTheme(theme)
      }
    } else if (collections.length > 0) {
      // If no collection is selected, use the first one
      const firstCollection = collections[0]
      const theme = getThemeByCollection(firstCollection.title)
      setTheme(theme)
    }
  }, [collections, selectedCollectionId, setTheme, getThemeByCollection])
}
