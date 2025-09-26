"use client"

import React from "react"

interface ToggleSwitcherProps {
  options: { label: string; value: string }[]
  selectedValue: string
  onChange: (value: string) => void
  className?: string
  optionClassName?: string | ((option: { label: string; value: string }, selected: boolean) => string)
}

export default function ToggleSwitcher({
  options,
  selectedValue,
  onChange,
  className = "",
  optionClassName,
}: ToggleSwitcherProps) {
  return (
    <div className={`flex rounded-[20px] bg-[white] w-fit border border-gray-200 ${className}`}>
      {options.map((option) => {
        const selected = selectedValue === option.value
        const customClass =
          typeof optionClassName === "function"
            ? optionClassName(option, selected)
            : optionClassName || ""
        return (
          <button
            key={option.value}
            onClick={() => onChange(option.value)}
            className={`px-4 py-2 rounded-[20px] h-full font-medium transition-all duration-100
              ${selected
              ? "bg-blue-600 text-white outline outline-[1px] outline-blue-700 z-10"
              : "bg-transparent text-gray-800 hover:bg-gray-200 opacity-50"
            }
              ${customClass}
            `}
          >
            {option.label}
          </button>
        )
      })}
    </div>
  )
}
