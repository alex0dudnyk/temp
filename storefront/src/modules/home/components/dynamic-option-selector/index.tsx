"use client"

import { useTranslation } from "@/hooks/use-translation"
import ToggleSwitcher from "@/modules/home/components/toggle-switch"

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
    <div className="pb-8 theme-selector-section">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">

        <div className="flex flex-col sm:flex-row items-center gap-4 ">
          {options.map((option) => (
            <div key={option.title} className="flex flex-col gap-5">
              {/* Translation needed */}
              <h2 className="text-2xl font-bold block">Select {option.title}</h2>
              <ToggleSwitcher
                options={[
                  { label: t("all"), value: "" },
                  ...option.values.map((value) => ({ label: value, value })),
                ]}
                selectedValue={option.selectedValue || ""}
                onChange={option.onChange}
                className="h-[48px]"
                optionClassName="w-[130px]"
              />
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}
