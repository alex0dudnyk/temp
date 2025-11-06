"use client"

import { MagnifyingGlassMini } from "@medusajs/icons"

import { useTranslation } from "@/hooks/use-translation"

const SearchInResults = ({ listName }: { listName?: string }) => {
  const { t } = useTranslation()
  const placeholder = listName
    ? t("searchInResults", { listName })
    : t("searchInProducts")

  return (
    <div className="group relative text-sm focus-within:border-neutral-500 rounded-t-lg focus-within:outline focus-within:outline-neutral-500">
      <input
        placeholder={placeholder}
        disabled
        className="w-full p-2 pr-8 focus:outline-none rounded-lg hover:cursor-not-allowed"
        title={t("installSearchProvider")}
      />
      <div className="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
        <MagnifyingGlassMini className="w-4 h-4 text-neutral-500" />
      </div>
    </div>
  )
}

export default SearchInResults
