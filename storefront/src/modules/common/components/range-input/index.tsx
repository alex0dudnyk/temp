import { debounce } from "lodash"
import { useCallback, useEffect } from "react"

const RangeInput = ({
  minQuantity,
  maxQuantity,
  selectedQuantity,
  onChange,
}: {
  minQuantity: number
  maxQuantity: number
  selectedQuantity: number
  onChange: (value: number) => void
}) => {
  const debouncedOnChange = useCallback(debounce(onChange, 10), [onChange])

  useEffect(() => {
    if (selectedQuantity > maxQuantity) {
      debouncedOnChange(maxQuantity)
    }
  }, [selectedQuantity])

  return (
    <input
      type="range"
      min={minQuantity}
      max={maxQuantity}
      step={minQuantity}
      value={selectedQuantity}
      onChange={(e) => debouncedOnChange(Number(e.target.value))}
      className="w-full h-2 bg-gray-600/50 rounded-lg appearance-none cursor-pointer slider theme-slider mb-4"
      style={{
        background:
          maxQuantity > minQuantity
            ? `linear-gradient(to right, var(--fc-accent, #10B981) 0%, var(--fc-accent, #10B981) ${
                ((selectedQuantity - minQuantity) /
                  (maxQuantity - minQuantity)) *
                100
              }%, var(--fc-green-light, #D1FAE5) ${
                ((selectedQuantity - minQuantity) /
                  (maxQuantity - minQuantity)) *
                100
              }%, var(--fc-green-light, #D1FAE5) 100%)`
            : "var(--fc-green-light, #D1FAE5)",
      }}
    />
  )
}

export default RangeInput
