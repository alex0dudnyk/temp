import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
import { debounce } from "lodash"
import { ChangeEvent, useCallback, useRef, useState } from "react"

const RangeInput = ({
  minQuantity,
  maxQuantity,
  selectedQuantity,
  onChange,
  coinsInPack,
}: {
  minQuantity: number
  maxQuantity: number
  selectedQuantity: number
  onChange: (value: number) => void
  coinsInPack: number
}) => {
  const [tooltipState, setTooltipState] = useState({
    isHovered: false,
    positionLeft: 0,
  })
  const rangeRef = useRef<HTMLInputElement>(null)
  const debouncedOnChange = useCallback(debounce(onChange, 10), [onChange])
  const { t } = useTranslation()
  const { theme } = useTheme()

  const updateThumbPosition = useCallback(
    (value: number) => {
      const input = rangeRef.current
      if (!input) return

      const { width } = input.getBoundingClientRect()
      const percent = (value - minQuantity) / (maxQuantity - minQuantity || 1)
      const position = percent * width
      setTooltipState((prev) => ({ ...prev, positionLeft: position }))
    },
    [minQuantity, maxQuantity]
  )

  // useEffect(() => {
  //   if (selectedQuantity > maxQuantity) {
  //     debouncedOnChange(maxQuantity)
  //   }
  // }, [selectedQuantity])

  const handleChange = (e: ChangeEvent<HTMLInputElement>) => {
    const value = Number(e.target.value)
    updateThumbPosition(value)
    debouncedOnChange(value)
  }

  return (
    <div className="relative w-full flex flex-col items-center">
      {/* label badge */}
      {tooltipState.isHovered && (
        <div
          className="absolute -top-16 z-10 transition-opacity duration-150 0.1s ease, opacity 0.15s ease"
          style={{
            left: `${tooltipState.positionLeft}px`,
            transform: "translateX(-50%)",
            opacity: tooltipState.isHovered ? 1 : 0,
            transition: "left 0.1s ease, opacity 0.15s ease",
          }}
        >
          <div
            className={`flex flex-col px-3 py-1 rounded-lg text-sm font-medium shadow-lg whitespace-nowrap bg-amber-50`}
          >
            <span>
              {selectedQuantity * coinsInPack} {t("coins")}
            </span>
            <span>{selectedQuantity} coin packs</span>
          </div>
        </div>
      )}

      <input
        ref={rangeRef}
        type="range"
        min={minQuantity}
        max={maxQuantity}
        step={minQuantity}
        onChange={handleChange}
        value={selectedQuantity}
        onMouseMove={(e) => updateThumbPosition(Number(e.currentTarget.value))}
        onKeyDown={(e) => {
          if (e.key === "Enter") {
            e.preventDefault()
            e.stopPropagation()
            // ensure latest value is propagated
            const value = Number((e.currentTarget as HTMLInputElement).value)
            updateThumbPosition(value)
            debouncedOnChange(value)
          }
        }}
        className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider theme-slider mb-4 custom-input"
        onMouseEnter={() =>
          setTooltipState((prev) => ({ ...prev, isHovered: true }))
        }
        onMouseLeave={() =>
          setTooltipState((prev) => ({ ...prev, isHovered: false }))
        }
        style={{
          background: "var(--fc-green-light, #D1FAE5)",
          // maxQuantity > minQuantity
          //   ? `linear-gradient(to right, var(--fc-accent, #10B981) 0%, var(--fc-accent, #10B981) ${
          //       ((selectedQuantity - minQuantity) /
          //         (maxQuantity - minQuantity)) *
          //       100
          //     }%, var(--fc-green-light, #D1FAE5) ${
          //       ((selectedQuantity - minQuantity) /
          //         (maxQuantity - minQuantity)) *
          //       100
          //     }%, var(--fc-green-light, #D1FAE5) 100%)`
          //   : "var(--fc-green-light, #D1FAE5)",
        }}
      />
    </div>
  )
}

export default RangeInput
