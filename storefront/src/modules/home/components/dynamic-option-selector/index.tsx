"use client"

import { useTranslation } from "@/hooks/use-translation"

interface OptionSelector {
  title: string
  values: string[]
  selectedValue: string | undefined
  onChange: (value: string) => void
}

interface DynamicOptionSelectorProps {
  options: OptionSelector[]
}

export default function DynamicOptionSelector({
  options,
}: DynamicOptionSelectorProps) {
  const { t } = useTranslation()
  
  if (options.length === 0) {
    return null
  }

  return (
    <div className="py-8 theme-selector-section">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="text-center mb-8">
          <h2 className="text-2xl font-bold mb-6">
            {t('chooseGameOptions')}
          </h2>

          <div className="flex flex-col sm:flex-row items-center justify-center gap-4 mb-4">
            {options.map((option) => (
              <div key={option.title} className="flex items-center gap-2">
                <label className="font-medium capitalize">
                  {option.title}:
                </label>
                <select
                  value={option.selectedValue || ""}
                  onChange={(e) => option.onChange(e.target.value)}
                  className="bg-gray-600/50 border border-gray-500 rounded-lg px-3 py-2 focus:outline-none focus:border-blue-500 min-w-[120px]"
                >
                  <option value="">{t('all')} {option.title}</option>
                  {option.values.map((value) => (
                    <option key={value} value={value}>
                      {value}
                    </option>
                  ))}
                </select>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}
