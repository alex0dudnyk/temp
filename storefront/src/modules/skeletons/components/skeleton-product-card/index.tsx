"use client"

const SkeletonProductCard = () => {
  return (
    <div className="grid grid-rows-1 lg:grid-cols-[383fr_257fr] gap-6 overflow-hidden relative">
      {/* Product Card Placeholder */}
      <div className="bg-gray-600/30 rounded-[20px] p-[20px] border animate-shimmer border-gray-500 hover:border-blue-500 transition-colors duration-200 theme-card flex-1">
        <div className="flex flex-col">
          {/* Header */}
          <div className="flex justify-between items-center mb-7">
            <div className="flex items-center gap-4">
              <div className="w-17 h-17 rounded-[20px] bg-gray-500/60" />
              <div>
                <div className="h-6 w-48 bg-gray-500/60 rounded mb-2" />
                <div className="h-4 w-32 bg-gray-500/60 rounded" />
              </div>
            </div>
            <div className="h-8 w-24 bg-gray-500/60 rounded" />
          </div>

          {/* Range slider placeholder */}
          <div className="mb-6">
            <div className="w-full h-32 bg-gray-500/40 rounded mb-4" />
            <div className="h-4 w-40 bg-gray-500/40 rounded" />
          </div>

          {/* Tags placeholder */}
          <div className="mb-6">
            <div className="flex gap-2 flex-wrap">
              {Array.from({ length: 3 }).map((_, idx) => (
                <span key={idx} className="px-3 py-1 rounded-full text-xs bg-gray-500/40" />
              ))}
            </div>
          </div>

          {/* Footer buttons placeholder */}
          <div className="flex justify-between items-center">
            <div className="flex items-center gap-2">
              <div className="h-4 w-24 bg-gray-500/40 rounded" />
            </div>
            <div className="h-10 w-24 bg-gray-500/60 rounded" />
          </div>
        </div>
      </div>

      {/* Price Chart Placeholder */}
      <div className="w-full flex-shrink-0 animate-shimmer rounded-[20px] bg-gray-500/40" />
    </div>
  )
}

export default SkeletonProductCard
