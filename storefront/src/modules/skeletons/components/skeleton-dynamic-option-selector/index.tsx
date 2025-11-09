"use client"

const SkeletonDynamicOptionSelector = () => {
  return (
    <div className="theme-selector-section">
      <div className="mx-auto max-w-[1300px] px-4 sm:px-6 lg:px-0 py-16">
        <div className="flex flex-col items-start gap-4 w-full">
          {/* Title placeholder */}
          <div className="h-[48px] w-48 bg-gray-500/10 rounded mb-4 sm:mb-0 animate-shimmer" />
          {/* Toggle buttons placeholder */}
          <div className="flex gap-4 w-full justify-center sm:justify-start">
            {Array.from({ length: 4 }).map((_, idx) => (
              <div
                key={idx}
                className="h-[48px] w-[130px] bg-gray-500/10 rounded animate-shimmer"
              />
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}

export default SkeletonDynamicOptionSelector
