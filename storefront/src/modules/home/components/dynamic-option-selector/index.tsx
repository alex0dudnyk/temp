"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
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
  const { colors } = useTheme()

  if (options.length === 0) {
    return null
  }

  return (
    <div className="theme-selector-section">
      <div className="mx-auto max-w-[1300px] px-4 sm:px-6 lg:px-0 py-16">
        <div className="flex flex-col sm:flex-row items-center gap-4 ">
          {options.map((option) => (
            <div key={option.title} className="flex flex-col gap-5">
              {/* Translation needed */}
              <h2
                className="text-[2rem] font-bold block"
                style={{ color: colors.primary }}
              >
                Select {option.title}
              </h2>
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
