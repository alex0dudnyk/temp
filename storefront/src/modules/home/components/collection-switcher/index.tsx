"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
import ToggleSwitcher from "@/modules/home/components/toggle-switch"
import { HttpTypes } from "@medusajs/types"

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
  const { colors, setTheme, getThemeByCollection } = useTheme()

  const handleCollectionSelect = (collectionId: string) => {
    const selectedCollection = collections.find((c) => c.id === collectionId)
    if (selectedCollection) {
      const newTheme = getThemeByCollection(selectedCollection.title)
      setTheme(newTheme)
    }
    onCollectionChange(collectionId)
  }

  const options = collections.map((collection) => ({
    label: collection.title,
    value: collection.id,
  }))

  return (
    <div>
      <div className="mx-auto max-w-[1300px] px-4 sm:px-6 lg:px-0">
        <div className="mb-6">
          <h2
            className="text-3xl font-bold sm:text-4xl"
            style={{ color: colors.primary }}
          >
            {t("whatAreYouInterestedIn")}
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
