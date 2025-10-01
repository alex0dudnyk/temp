"use client"

import { HttpTypes } from "@medusajs/types"
import { useTheme } from "@/lib/context/theme-context"
import { useTranslation } from "@/hooks/use-translation"
import ToggleSwitcher from "@/modules/home/components/toggle-switch"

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

  const options = collections.map(collection => ({
    label: collection.title,
    value: collection.id,
  }))

  return (
    <div className="py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="mb-5">
          <h2 className="text-3xl font-bold sm:text-4xl mb-3">
            {t('whatAreYouInterestedIn')}
          </h2>
        </div>
        <ToggleSwitcher
          className="h-20"
          optionClassName="w-56"
          options={options}
          selectedValue={selectedCollectionId ?? ""}
          onChange={handleCollectionSelect}
        />
      </div>
    </div>
  )
}