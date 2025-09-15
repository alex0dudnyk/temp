"use client"

import { useState, useEffect, useRef } from "react"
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

  // Generate mock price data based on selected range
  useEffect(() => {
    const generatePriceData = (range: TimeRange): PriceData[] => {
      const data: PriceData[] = []
      const basePrice = currentPrice
      
      if (range === 'day') {
        // 24 hours with more realistic price movements
        for (let i = 0; i < 24; i++) {
          const hour = i.toString().padStart(2, '0') + ':00'
          // More realistic price variation with market hours effect
          const marketEffect = i >= 9 && i <= 17 ? 1.2 : 0.8 // Higher volatility during market hours
          const trend = Math.sin(i * 0.3) * 0.2 // Daily trend
          const noise = (Math.random() - 0.5) * 0.15 * marketEffect // Random noise
          const variation = (trend + noise) * basePrice
          data.push({
            time: hour,
            price: Math.max(0.1, basePrice + variation)
          })
        }
      } else if (range === 'week') {
        // 7 days with weekend effect
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        for (let i = 0; i < 7; i++) {
          const weekendEffect = i >= 5 ? 0.7 : 1.0 // Lower volatility on weekends
          const trend = Math.sin(i * 0.8) * 0.3 // Weekly trend
          const noise = (Math.random() - 0.5) * 0.2 * weekendEffect
          const variation = (trend + noise) * basePrice
          data.push({
            time: days[i],
            price: Math.max(0.1, basePrice + variation)
          })
        }
      } else {
        // 30 days, showing every 3rd day with monthly trend
        for (let i = 0; i < 30; i += 3) {
          const date = new Date()
          date.setDate(date.getDate() - (29 - i))
          const day = date.getDate().toString()
          const trend = Math.sin(i * 0.2) * 0.4 // Monthly trend
          const noise = (Math.random() - 0.5) * 0.3
          const variation = (trend + noise) * basePrice
          data.push({
            time: day,
            price: Math.max(0.1, basePrice + variation)
          })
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

  const getChartPath = () => {
    if (priceData.length === 0) return ''
    
    const { width, height, padding } = getChartDimensions()
    const chartWidth = width - padding.left - padding.right
    const chartHeight = height - padding.top - padding.bottom
    
    const minPrice = Math.min(...priceData.map(d => d.price))
    const maxPrice = Math.max(...priceData.map(d => d.price))
    const priceRange = maxPrice - minPrice || 1
    
    const points = priceData.map((point, index) => {
      const x = padding.left + (index / (priceData.length - 1)) * chartWidth
      const y = padding.top + ((maxPrice - point.price) / priceRange) * chartHeight
      return `${x},${y}`
    })
    
    return `M ${points.join(' L ')}`
  }

  const getAreaPath = () => {
    if (priceData.length === 0) return ''
    
    const { width, height, padding } = getChartDimensions()
    const chartWidth = width - padding.left - padding.right
    const chartHeight = height - padding.top - padding.bottom
    
    const minPrice = Math.min(...priceData.map(d => d.price))
    const maxPrice = Math.max(...priceData.map(d => d.price))
    const priceRange = maxPrice - minPrice || 1
    
    const points = priceData.map((point, index) => {
      const x = padding.left + (index / (priceData.length - 1)) * chartWidth
      const y = padding.top + ((maxPrice - point.price) / priceRange) * chartHeight
      return `${x},${y}`
    })
    
    const firstPoint = points[0]
    const lastPoint = points[points.length - 1]
    const bottomY = padding.top + chartHeight
    
    return `M ${firstPoint} L ${points.join(' L ')} L ${lastPoint.split(',')[0]},${bottomY} L ${firstPoint.split(',')[0]},${bottomY} Z`
  }

  const getYAxisLabels = () => {
    if (priceData.length === 0) return []
    
    const minPrice = Math.min(...priceData.map(d => d.price))
    const maxPrice = Math.max(...priceData.map(d => d.price))
    const priceRange = maxPrice - minPrice
    
    const labels = []
    for (let i = 0; i <= 4; i++) {
      // Invert the order: highest price at top (i=0), lowest at bottom (i=4)
      const price = maxPrice - (priceRange * i / 4)
      labels.push({
        value: price,
        y: 20 + (i * 40)
      })
    }
    
    return labels
  }

  const getXAxisLabels = () => {
    if (priceData.length === 0) return []
    
    const { width, padding } = getChartDimensions()
    const chartWidth = width - padding.left - padding.right
    
    const step = Math.max(1, Math.floor(priceData.length / 6))
    const labels = []
    
    for (let i = 0; i < priceData.length; i += step) {
      const x = padding.left + (i / (priceData.length - 1)) * chartWidth
      labels.push({
        value: priceData[i].time,
        x: x
      })
    }
    
    // Add last label if not already included
    if (priceData.length > 0 && labels[labels.length - 1]?.value !== priceData[priceData.length - 1].time) {
      const x = padding.left + chartWidth
      labels.push({
        value: priceData[priceData.length - 1].time,
        x: x
      })
    }
    
    return labels
  }

  const handleMouseMove = (event: React.MouseEvent<SVGSVGElement>) => {
    if (!svgRef.current) return
    
    const rect = svgRef.current.getBoundingClientRect()
    const x = event.clientX - rect.left
    const { width, padding } = getChartDimensions()
    const chartWidth = width - padding.left - padding.right
    
    const index = Math.round(((x - padding.left) / chartWidth) * (priceData.length - 1))
    
    if (index >= 0 && index < priceData.length) {
      setHoveredIndex(index)
    }
  }

  const handleMouseLeave = () => {
    setHoveredIndex(null)
  }

  const getThemeColors = () => {
    if (theme === 'wow') {
      return {
        line: '#FFA600',
        area: 'rgba(255, 166, 0, 0.2)',
        text: '#FFFFFF',
        background: '#1E3A8A'
      }
    } else {
      return {
        line: '#10B981',
        area: 'rgba(16, 185, 129, 0.2)',
        text: '#1F2937',
        background: '#F0FDF4'
      }
    }
  }

  const colors = getThemeColors()

  return (
    <div className="bg-gray-600/30 rounded-xl p-6 border border-gray-500 theme-card price-chart-container">
      <div className="flex items-center justify-between mb-4">
        <div>
          <div className="flex items-center justify-between mb-1">
            <h3 className="text-lg font-semibold text-blue-600">
              {currentPrice.toFixed(2).replace('.', ',')} $ - {productTitle}
            </h3>
            {priceData.length > 0 && (
              <span className={`flex items-center gap-1 text-sm font-medium percentage-change ${
                currentPrice >= priceData[0].price ? 'text-green-500' : 'text-red-500'
              }`}>
                <span>{currentPrice >= priceData[0].price ? '↗' : '↓'}</span>
                {Math.abs(((currentPrice - priceData[0].price) / priceData[0].price * 100)).toFixed(0)}%
              </span>
            )}
          </div>
          <p className="text-sm text-gray-600 mb-2 price-subtitle">
            Price {selectedRange === 'day' ? t('priceToday') : selectedRange === 'week' ? t('priceThisWeek') : t('priceThisMonth')}
          </p>
          {priceData.length > 0 && (
            <div className="flex items-center gap-4 text-sm opacity-70">
              <span>
                Min: ${Math.min(...priceData.map(d => d.price)).toFixed(2).replace('.', ',')}
              </span>
              <span>
                Max: ${Math.max(...priceData.map(d => d.price)).toFixed(2).replace('.', ',')}
              </span>
            </div>
          )}
        </div>
        <div className="relative">
          <select
            value={selectedRange}
            onChange={(e) => setSelectedRange(e.target.value as TimeRange)}
            className="bg-white text-gray-800 px-3 py-1 rounded-lg border border-gray-300 focus:border-blue-500 focus:outline-none"
          >
            <option value="day">{t('today')}</option>
            <option value="week">{t('week')}</option>
            <option value="month">{t('month')}</option>
          </select>
        </div>
      </div>

      <div className="relative w-full overflow-hidden">
        <svg
          ref={svgRef}
          width={getChartDimensions().width}
          height={getChartDimensions().height}
          className="w-full h-auto max-w-full"
          viewBox={`0 0 ${getChartDimensions().width} ${getChartDimensions().height}`}
          onMouseMove={handleMouseMove}
          onMouseLeave={handleMouseLeave}
        >
          {/* Grid lines */}
          {priceData.map((_, index) => {
            const { width, height, padding } = getChartDimensions()
            const chartWidth = width - padding.left - padding.right
            const x = padding.left + (index / (priceData.length - 1)) * chartWidth
            
            return (
              <line
                key={`grid-${index}`}
                x1={x}
                y1={padding.top}
                x2={x}
                y2={padding.top + (height - padding.top - padding.bottom)}
                stroke="rgba(0, 0, 0, 0.1)"
                strokeWidth="1"
                strokeDasharray="2,2"
              />
            )
          })}
          
          {/* Area under the curve */}
          <path
            d={getAreaPath()}
            fill={colors.area}
          />
          
          {/* Price line */}
          <path
            d={getChartPath()}
            fill="none"
            stroke={colors.line}
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            className="chart-line"
          >
            <animate
              attributeName="stroke-dasharray"
              values="0,1000;1000,0"
              dur="1s"
              fill="freeze"
            />
          </path>
          
          {/* Y-axis labels */}
          {getYAxisLabels().map((label, index) => {
            const { width, padding } = getChartDimensions()
            return (
              <g key={index}>
                <text
                  x={padding.left - 5}
                  y={label.y + 5}
                  fill={colors.text}
                  fontSize="12"
                  textAnchor="end"
                >
                  ${label.value.toFixed(0)}
                </text>
                <line
                  x1={padding.left}
                  y1={label.y}
                  x2={width - padding.right}
                  y2={label.y}
                  stroke="rgba(255, 255, 255, 0.1)"
                  strokeWidth="1"
                />
              </g>
            )
          })}
          
          {/* X-axis labels */}
          {getXAxisLabels().map((label, index) => {
            const { height, padding } = getChartDimensions()
            return (
              <text
                key={index}
                x={label.x}
                y={height - padding.bottom + 15}
                fill={colors.text}
                fontSize="12"
                textAnchor="middle"
              >
                {label.value}
              </text>
            )
          })}
          
          {/* Hover indicator */}
          {hoveredIndex !== null && priceData[hoveredIndex] && (() => {
            const { width, height, padding } = getChartDimensions()
            const chartWidth = width - padding.left - padding.right
            const chartHeight = height - padding.top - padding.bottom
            const minPrice = Math.min(...priceData.map(d => d.price))
            const maxPrice = Math.max(...priceData.map(d => d.price))
            const priceRange = maxPrice - minPrice || 1
            
            const x = padding.left + (hoveredIndex / (priceData.length - 1)) * chartWidth
            const y = padding.top + ((maxPrice - priceData[hoveredIndex].price) / priceRange) * chartHeight
            
            return (
              <g>
                <line
                  x1={x}
                  y1={padding.top}
                  x2={x}
                  y2={padding.top + chartHeight}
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
        
        {/* Tooltip */}
        {hoveredIndex !== null && priceData[hoveredIndex] && (() => {
          const { width, padding } = getChartDimensions()
          const chartWidth = width - padding.left - padding.right
          const x = padding.left + (hoveredIndex / (priceData.length - 1)) * chartWidth
          
          return (
            <div
              className="absolute bg-white text-gray-800 px-3 py-2 rounded-lg shadow-lg text-sm font-medium whitespace-nowrap z-10"
              style={{
                left: `${x}px`,
                top: '10px',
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
