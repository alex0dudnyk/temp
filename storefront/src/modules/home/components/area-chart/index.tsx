"use client"

import { VariantPriceHistory } from "@/types/price-history"
import { HttpTypes } from "@medusajs/types"
import { memo, useState } from "react"
import {
  Area,
  AreaChart,
  ResponsiveContainer,
  Tooltip,
  TooltipProps,
  XAxis,
  YAxis,
} from "recharts"

type ChartDataPoint = {
  time: string
  price: number
}

const daysOptions = [
  { value: 7, label: "7 Days" },
  { value: 3, label: "3 Days" },
  { value: 1, label: "Today" },
]

interface IPriceChart {
  isPdp?: boolean
  variant: HttpTypes.StoreProductVariant
  priceHistoryBuckets: VariantPriceHistory[][]
}

export const PriceChart = memo(
  ({ isPdp, variant, priceHistoryBuckets }: IPriceChart) => {
    if (!variant.calculated_price) {
      return null
    }

    const [selectedDaysCount, setSelectedDaysCount] = useState<1 | 3 | 7>(
      !isPdp ? 1 : 7
    )
    const [isOpen, setIsOpen] = useState(false)

    const requiredPrice = variant.calculated_price.calculated_amount || 0
    const requiredQuantity =
      (variant.metadata?.required_quantity as number) || 1

    const chartData = transformHistoryToChartData(
      priceHistoryBuckets,
      selectedDaysCount
    )

    const handleDaysChange = (value: (typeof daysOptions)[number]) => {
      if (daysOptions.some((option) => option.value === value.value)) {
        setSelectedDaysCount(value.value)
        setIsOpen(false)
      }
    }

    return (
      <div className="w-full h-80 bg-transparent rounded-xl shadow-md p-4 overflow-hidden flex flex-col">
        <div className="flex items-center justify-between mb-2">
          <h2 className="text-lg font-semibold">
            {requiredPrice} $ –{" "}
            <span className="text-gray-600">{requiredQuantity} Coins</span>{" "}
            {isPdp && (
              <span className="text-sm text-gray-400">Current price</span>
            )}
          </h2>
          {isPdp ? (
            <div className="relative">
              <button
                onClick={() => setIsOpen(!isOpen)}
                className="w-[85px] text-[#606463] flex items-center gap-[10px] text-sm font-medium px-2 py-1"
                aria-label="Select days range"
              >
                <span>
                  {
                    daysOptions.find(
                      (option) => option.value === selectedDaysCount
                    )?.label
                  }
                </span>
                <svg
                  className="w-4 h-4"
                  viewBox="0 0 16 16"
                  fill="none"
                  xmlns="http://www.w3.org/2000/svg"
                >
                  <path
                    d="M14.3644 5.29246C14.1769 5.10499 13.9226 4.99968 13.6574 4.99968C13.3923 4.99968 13.138 5.10499 12.9504 5.29246L8.00044 10.2425L3.05044 5.29246C2.86184 5.1103 2.60924 5.00951 2.34704 5.01179C2.08484 5.01407 1.83403 5.11924 1.64862 5.30464C1.46321 5.49005 1.35805 5.74086 1.35577 6.00306C1.35349 6.26526 1.45428 6.51786 1.63644 6.70646L7.29344 12.3635C7.48097 12.5509 7.73528 12.6562 8.00044 12.6562C8.2656 12.6562 8.51991 12.5509 8.70744 12.3635L14.3644 6.70646C14.5519 6.51894 14.6572 6.26463 14.6572 5.99946C14.6572 5.7343 14.5519 5.47999 14.3644 5.29246Z"
                    fill="#606463"
                  />
                </svg>
              </button>
              {isOpen && (
                <div className="absolute w-[85px] right-0 mt-2 w-32 rounded-md shadow-xl bg-white z-50">
                  {daysOptions
                    .filter((option) => option.value !== selectedDaysCount)
                    .map((option) => (
                      <button
                        key={option.value}
                        onClick={() => handleDaysChange(option)}
                        className={`w-full text-left p-2 hover:bg-gray-50 text-sm ${
                          selectedDaysCount === option.value
                            ? "bg-blue-50 text-blue-600"
                            : "text-gray-700"
                        }`}
                      >
                        {option.label}
                      </button>
                    ))}
                </div>
              )}
            </div>
          ) : (
            <span className="text-sm text-gray-400">Current price</span>
          )}
        </div>

        <div className="flex-1 flex items-end" style={{ height: "80%" }}>
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart
              data={chartData.data}
              margin={{ left: 0, right: 0, top: 0, bottom: 0 }}
            >
              <defs>
                <linearGradient id="colorPrice" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="#00D05D" stopOpacity={1} />
                  <stop offset="70%" stopColor="#00D05D" stopOpacity={0} />
                </linearGradient>
              </defs>

              <XAxis
                padding={{ left: 0, right: 40 }}
                tickMargin={0}
                dataKey="time"
                axisLine={false}
                tickLine={false}
                tick={{ dy: 10 }}
                tickSize={0.2}
                interval={0}
                tickFormatter={(time) => time}
              />
              <YAxis
                tickFormatter={(value) => `$${value.toFixed(2)}`}
                domain={chartData.domain}
                axisLine={false}
                tickLine={false}
              />
              <Tooltip
                content={<CustomTooltip requiredQuantity={requiredQuantity} />}
              />
              <Area
                widths={"100%"}
                type="monotone"
                dataKey="price"
                stroke="#00D05D"
                strokeWidth={3}
                fill="url(#colorPrice)"
                dot={false}
                activeDot={{
                  r: 6,
                  fill: "#16a34a",
                  stroke: "#fff",
                  strokeWidth: 2,
                }}
              />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </div>
    )
  }
)

PriceChart.displayName = "PriceChart"

// helper functions
function transformHistoryToChartData(
  priceHistoryDays: VariantPriceHistory[][],
  daysToShow: 1 | 3 | 7
): { data: ChartDataPoint[]; domain: [number, number] } {
  const baseTimesMap: Record<number, string[]> = {
    1: ["00:00", "04:00", "08:00", "12:00", "16:00", "20:00"],
    3: ["00:00", "12:00"],
    7: ["00:00"],
  }

  const baseTimes = baseTimesMap[daysToShow]

  const selectedDays = priceHistoryDays.slice(-daysToShow)

  const now = new Date()

  const data: ChartDataPoint[] = []

  selectedDays.forEach((dayHistory, dayIndex) => {
    const date = new Date()
    date.setDate(now.getDate() - (selectedDays.length - 1 - dayIndex))
    const dateLabel = date.toLocaleDateString("uk-UA", {
      day: "2-digit",
      month: "2-digit",
    })

    const parsed = dayHistory.map((h) => ({
      ...h,
      date: new Date(h.created_at),
    }))

    baseTimes.forEach((time) => {
      const [hours, minutes] = time.split(":").map(Number)
      const target = new Date(
        date.getFullYear(),
        date.getMonth(),
        date.getDate(),
        hours,
        minutes,
        0,
        0
      )

      let closest = parsed[0]
      let minDiff = Infinity
      for (const r of parsed) {
        const diff = Math.abs(r.date.getTime() - target.getTime())
        if (diff < minDiff) {
          closest = r
          minDiff = diff
        }
      }

      let label = ""
      if (daysToShow === 7) label = dateLabel
      else if (daysToShow === 3) label = `${dateLabel} ${time}`
      else label = time

      data.push({
        time: label,
        price: +(closest?.amount ?? 0),
      })
    })
  })

  const prices = data.map((d) => d.price)
  const minPrice = Math.min(...prices)
  const maxPrice = Math.max(...prices)
  const padding = (maxPrice - minPrice) * 0.1
  const domain: [number, number] = [
    Math.max(0.01, +(minPrice - padding).toFixed(2)),
    +(maxPrice + padding).toFixed(2),
  ]

  return { data, domain }
}

function CustomTooltip({
  active,
  payload,
  requiredQuantity,
}: TooltipProps & { requiredQuantity: number }) {
  if (active && payload && payload.length) {
    const price = payload[0].value
    return (
      <div className="bg-white shadow-md px-3 py-2 rounded-md border">
        <p className="text-sm font-medium text-gray-700">
          {requiredQuantity} Coins –{" "}
          <span className="font-bold text-green-600">${price.toFixed(2)}</span>
        </p>
      </div>
    )
  }
  return null
}
