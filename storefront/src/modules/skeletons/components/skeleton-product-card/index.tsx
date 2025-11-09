"use client"

const SkeletonProductCard = () => {
  return (
    <div className="grid grid-rows-1 lg:grid-cols-[383fr_257fr] gap-6 overflow-hidden relative">
      {/* Product Card Placeholder */}
      <div className="shadow-md bg-gray-600/10 rounded-[20px] p-[20px] border animate-shimmer border-gray-500 hover:border-blue-500 transition-colors duration-200 theme-card flex-1">
        <div className="flex flex-col">
          {/* Header */}
          <div className="flex justify-between items-center mb-7">
            <div className="flex items-center gap-4">
              <div className="w-[80px] h-[80px] rounded-[50%] bg-gray-500/10" />
              <div>
                <div className="h-[32px] w-48 bg-gray-500/10 rounded mb-2" />
                <div className="h-[20px] w-32 bg-gray-500/10 rounded" />
              </div>
            </div>
            <div className="h-[40px] w-24 bg-gray-500/10 rounded" />
          </div>

          {/* Range slider placeholder */}
          <div className="mb-6">
            <div className="w-full h-[66px] bg-gray-500/10 rounded mb-4" />
            <div className="flex align-center gap-2">
              <div className="h-4 w-40 bg-gray-500/10 rounded" />
              {/* Tags placeholder */}
              <div className="flex gap-2 flex-wrap">
                {Array.from({ length: 3 }).map((_, idx) => (
                  <span
                    key={idx}
                    className="px-3 py-1 h-[24px] w-[51px] rounded-full text-xs bg-gray-500/10"
                  />
                ))}
              </div>
            </div>
          </div>

          {/* Footer buttons placeholder */}
          <div className="flex justify-end items-center">
            <div className="h-10 w-24 bg-gray-500/10 rounded-full" />
          </div>
        </div>
      </div>

      {/* Price Chart Placeholder */}
      <div className="theme-card w-full flex-shrink-0 animate-shimmer rounded-[20px]" />
    </div>
  )
}

export default SkeletonProductCard
