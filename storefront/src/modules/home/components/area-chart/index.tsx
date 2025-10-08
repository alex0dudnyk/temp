"use client"

import { memo , useMemo} from "react"
import {
  AreaChart,
  Area,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
} from "recharts"
import { HttpTypes } from "@medusajs/types"

const generateMockData = (requiredPrice: number): any => {
  const baseTimes = ["00:00", "04:00", "08:00", "12:00", "16:00", "20:00"]


  const data = baseTimes.map((time) => {
    const deviation = (Math.random() * 4 - 2)
    const price = parseFloat((requiredPrice + deviation).toFixed(2))

    return { time, price }
  })

  const domain: [number, number] = [
    Math.max(0, requiredPrice - 2),
    requiredPrice + 2,
  ]

  return { data, domain }
}

const CustomTooltip = ({ active, payload }: any) => {
  if (active && payload && payload.length) {
    const price = payload[0].value
    return (
      <div className="bg-white shadow-md px-3 py-2 rounded-md border">
        <p className="text-sm font-medium text-gray-700">
          1000K Coins –{" "}
          <span className="font-bold text-green-600">${price.toFixed(2)}</span>
        </p>
      </div>
    )
  }
  return null
}

interface IPriceChart {
  isPdp?: boolean
  variant: HttpTypes.StoreProductVariant
}

export const PriceChart = memo(({ isPdp, variant }: IPriceChart) => {
  if (!variant.calculated_price) {
    return null
  }

  const requiredPrice = variant.calculated_price.calculated_amount || 0;
  const requiredQuantity = variant.metadata?.required_quantity as number || 1;

  const mockData = useMemo(() => generateMockData(requiredPrice), [requiredPrice])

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
        <span className="text-sm text-gray-400">
          {isPdp ? "Today" : "Current price"}
        </span>
      </div>

      <div className="flex-1 flex items-end" style={{ height: "80%" }}>
        <ResponsiveContainer width="100%" height="100%">
          <AreaChart
            data={mockData.data}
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
              // renderTick={(props) => {
              //     const { x, y, payload } = props;
              //     return (
              //         <g key={payload.value}>
              //             <text x={x} y={y + 8} textAnchor="middle" fill="#000" fontSize="12">{payload.value}</text>
              //             <line
              //                 x1={x}
              //                 y1={y - 4}
              //                 x2={x}
              //                 y2={10}
              //                 stroke="#BDBDBD"
              //                 strokeDasharray="3 3"
              //                 strokeWidth={1}
              //             />
              //         </g>
              //     );
              // }}
            />
            <YAxis
              tickFormatter={(value) => `$${value}`}
              domain={mockData.domain}
              axisLine={false}
              tickLine={false}
            />
            <Tooltip content={<CustomTooltip />} />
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
})

PriceChart.displayName = "PriceChart"
