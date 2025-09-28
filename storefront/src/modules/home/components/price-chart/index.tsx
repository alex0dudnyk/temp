"use client"

import { useState, useEffect, useRef, useMemo } from "react"
import { useTheme } from "@/lib/context/theme-context"
import { useTranslation } from "@/hooks/use-translation"

interface PriceData {
  time: string
  price: number
}

interface PriceChartProps {
  productTitle: string
  currentPrice: number
}

type TimeRange = 'day' | 'week' | 'month'

export default function PriceChart({ productTitle, currentPrice }: PriceChartProps) {
  const { t } = useTranslation()
  const { theme } = useTheme()
  const [selectedRange, setSelectedRange] = useState<TimeRange>('day')
  const [hoveredIndex, setHoveredIndex] = useState<number | null>(null)
  const [priceData, setPriceData] = useState<PriceData[]>([])
  const svgRef = useRef<SVGSVGElement>(null)

  useEffect(() => {
    const generatePriceData = (range: TimeRange): PriceData[] => {
      const data: PriceData[] = []
      const basePrice = currentPrice
      if (range === 'day') {
        for (let i = 0; i < 24; i++) {
          const hour = i.toString().padStart(2, '0') + ':00'
          const marketEffect = i >= 9 && i <= 17 ? 1.2 : 0.8
          const trend = Math.sin(i * 0.3) * 0.2
          const noise = (Math.random() - 0.5) * 0.15 * marketEffect
          const variation = (trend + noise) * basePrice
          data.push({ time: hour, price: Math.max(0.1, basePrice + variation) })
        }
      } else if (range === 'week') {
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        for (let i = 0; i < 7; i++) {
          const weekendEffect = i >= 5 ? 0.7 : 1.0
          const trend = Math.sin(i * 0.8) * 0.3
          const noise = (Math.random() - 0.5) * 0.2 * weekendEffect
          const variation = (trend + noise) * basePrice
          data.push({ time: days[i], price: Math.max(0.1, basePrice + variation) })
        }
      } else {
        for (let i = 0; i < 30; i += 3) {
          const date = new Date()
          date.setDate(date.getDate() - (29 - i))
          const day = date.getDate().toString()
          const trend = Math.sin(i * 0.2) * 0.4
          const noise = (Math.random() - 0.5) * 0.3
          const variation = (trend + noise) * basePrice
          data.push({ time: day, price: Math.max(0.1, basePrice + variation) })
        }
      }
      return data
    }
    setPriceData(generatePriceData(selectedRange))
  }, [selectedRange, currentPrice])

  const getChartDimensions = () => {
    const isMobile = typeof window !== 'undefined' && window.innerWidth < 768
    return {
      width: isMobile ? 320 : 380,
      height: isMobile ? 180 : 200,
      padding: { top: 20, right: 20, bottom: 40, left: isMobile ? 35 : 45 }
    }
  }

  const chartDims = getChartDimensions()

  const minPrice = useMemo(() => Math.min(...priceData.map(d => d.price)), [priceData])
  const maxPrice = useMemo(() => Math.max(...priceData.map(d => d.price)), [priceData])
  const priceRange = maxPrice - minPrice || 1

  const chartWidth = chartDims.width - chartDims.padding.left - chartDims.padding.right
  const chartHeight = chartDims.height - chartDims.padding.top - chartDims.padding.bottom

  const getPoints = () =>
    priceData.map((point, index) => {
      const x = chartDims.padding.left + (index / (priceData.length - 1)) * chartWidth
      const y = chartDims.padding.top + ((maxPrice - point.price) / priceRange) * chartHeight
      return [x, y]
    })

  const chartPath = useMemo(() => {
    if (priceData.length === 0) return ''
    const points = getPoints()
    return `M ${points.map(([x, y]) => `${x},${y}`).join(' L ')}`
  }, [priceData, chartDims])

  const areaPath = useMemo(() => {
    if (priceData.length === 0) return ''
    const points = getPoints()
    const firstPoint = points[0]
    const lastPoint = points[points.length - 1]
    const bottomY = chartDims.padding.top + chartHeight
    return `M ${firstPoint[0]},${firstPoint[1]} L ${points.map(([x, y]) => `${x},${y}`).join(' L ')} L ${lastPoint[0]},${bottomY} L ${firstPoint[0]},${bottomY} Z`
  }, [priceData, chartDims])

  const getYAxisLabels = () => {
    const labels = []
    for (let i = 0; i <= 4; i++) {
      const price = maxPrice - (priceRange * i / 4)
      labels.push({
        value: price,
        y: chartDims.padding.top + (i * chartHeight / 4)
      })
    }
    return labels
  }

  const getXAxisLabels = () => {
    const step = Math.max(1, Math.floor(priceData.length / 6))
    const labels = []
    for (let i = 0; i < priceData.length; i += step) {
      const x = chartDims.padding.left + (i / (priceData.length - 1)) * chartWidth
      labels.push({ value: priceData[i].time, x })
    }
    if (priceData.length > 0 && labels[labels.length - 1]?.value !== priceData[priceData.length - 1].time) {
      const x = chartDims.padding.left + chartWidth
      labels.push({ value: priceData[priceData.length - 1].time, x })
    }
    return labels
  }

  const handleMouseMove = (event: React.MouseEvent<SVGSVGElement>) => {
    if (!svgRef.current) return
    const svg = svgRef.current
    const point = svg.createSVGPoint()
    point.x = event.clientX
    point.y = event.clientY
    const cursor = point.matrixTransform(svg.getScreenCTM()?.inverse())
    const x = cursor.x
    const index = Math.round(((x - chartDims.padding.left) / chartWidth) * (priceData.length - 1))
    if (index >= 0 && index < priceData.length) setHoveredIndex(index)
  }

  const handleMouseLeave = () => setHoveredIndex(null)

  const getThemeColors = () => theme === 'wow'
    ? { line: '#FFA600', area: 'rgba(255, 166, 0, 0.2)', text: '#FFFFFF', background: '#1E3A8A' }
    : { line: '#66e39e', area: 'rgba(16, 185, 129, 0.2)', text: '#1F2937', background: '#E3F5F0' }

  const colors = getThemeColors()

  // ...imports and component code above remain unchanged

  return (
    <div className="bg-gray-600/30 rounded-[20px] p-6 border border-gray-500 theme-card price-chart-container">
      <div className="flex items-center justify-between mb-4">
        <div>
          <h3 className="text-lg font-semibold text-blue-600">
            {currentPrice.toFixed(2).replace('.', ',')} $ - {productTitle}
          </h3>
        </div>
      </div>
      <div className="relative w-full overflow-hidden">
        <svg
          ref={svgRef}
          width={chartDims.width}
          height={chartDims.height}
          className="w-full h-auto max-w-full"
          viewBox={`0 0 ${chartDims.width} ${chartDims.height}`}
          onMouseMove={handleMouseMove}
          onMouseLeave={handleMouseLeave}
        >
          {priceData.map((_, index) => {
            const x = chartDims.padding.left + (index / (priceData.length - 1)) * chartWidth
            return (
              <line
                key={`grid-${index}`}
                x1={x}
                y1={chartDims.padding.top}
                x2={x}
                y2={chartDims.padding.top + chartHeight}
                stroke="rgba(0, 0, 0, 0.1)"
                strokeWidth="1"
                strokeDasharray="2,2"
              />
            )
          })}
          <path
            d={areaPath}
            fill={colors.area}
          />
          <path
            d={chartPath}
            fill="none"
            stroke={colors.line}
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            className="chart-line"
          />
          {getYAxisLabels().map((label, index) => (
            <g key={index}>
              <text
                x={chartDims.padding.left - 5}
                y={label.y + 5}
                fill={colors.text}
                fontSize="12"
                textAnchor="end"
              >
                ${label.value.toFixed(0)}
              </text>
              <line
                x1={chartDims.padding.left}
                y1={label.y}
                x2={chartDims.width - chartDims.padding.right}
                y2={label.y}
                stroke="rgba(255, 255, 255, 0.1)"
                strokeWidth="1"
              />
            </g>
          ))}
          {getXAxisLabels().map((label, index) => (
            <text
              key={index}
              x={label.x}
              y={chartDims.height - chartDims.padding.bottom + 15}
              fill={colors.text}
              fontSize="12"
              textAnchor="middle"
            >
              {label.value}
            </text>
          ))}
          {hoveredIndex !== null && priceData[hoveredIndex] && (() => {
            const x = chartDims.padding.left + (hoveredIndex / (priceData.length - 1)) * chartWidth
            const y = chartDims.padding.top + ((maxPrice - priceData[hoveredIndex].price) / priceRange) * chartHeight
            return (
              <g>
                <line
                  x1={x}
                  y1={chartDims.padding.top}
                  x2={x}
                  y2={chartDims.padding.top + chartHeight}
                  stroke={colors.line}
                  strokeWidth="1"
                  strokeDasharray="5,5"
                />
                <circle
                  cx={x}
                  cy={y}
                  r="6"
                  fill="white"
                  stroke={colors.line}
                  strokeWidth="2"
                />
              </g>
            )
          })()}
        </svg>
        {hoveredIndex !== null && priceData[hoveredIndex] && (() => {
          const x = chartDims.padding.left + (hoveredIndex / (priceData.length - 1)) * chartWidth
          const y = chartDims.padding.top + ((maxPrice - priceData[hoveredIndex].price) / priceRange) * chartHeight
          return (
            <div
              className="absolute bg-white text-gray-800 px-3 py-2 rounded-lg shadow-lg text-sm font-medium whitespace-nowrap z-10 pointer-events-none"
              style={{
                left: `${x}px`,
                top: `${y - 50}px`,
                transform: 'translateX(-50%)'
              }}
            >
              {productTitle} - {priceData[hoveredIndex].price.toFixed(2).replace('.', ',')} $
            </div>
          )
        })()}
      </div>
    </div>
  )
}
