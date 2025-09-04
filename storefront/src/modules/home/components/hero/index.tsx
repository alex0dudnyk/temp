import LocalizedClientLink from "@/modules/common/components/localized-client-link"

export default function Hero() {
  return (
    <div className="relative overflow-hidden">
      {/* Background image placeholder - you can replace this with actual background */}
      <div className="absolute inset-0 bg-gradient-to-r from-purple-900/20 to-blue-900/20"></div>
      
      <div className="relative mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 py-24">
        <div className="flex flex-col lg:flex-row items-center gap-12">
          {/* Left side - Content */}
          <div className="flex-1 text-center lg:text-left">
            <div className="max-w-2xl">
              <h1 className="text-4xl sm:text-5xl lg:text-6xl font-bold text-white mb-6">
                Lorem Ipsum
              </h1>
              <p className="text-lg text-gray-300 mb-8 leading-relaxed">
                Lorem ipsum dolor sit amet consectetur. Nunc justo nulla eget ac tellus. 
                Lacus vestibulum viverra nec imperdiet cursus nulla pulvinar luctus hac.
              </p>
              <LocalizedClientLink
                href="/store"
                className="inline-flex items-center text-blue-400 hover:text-blue-300 font-medium transition-colors duration-200"
              >
                Більше →
              </LocalizedClientLink>
            </div>
          </div>
          
          {/* Right side - Character image placeholder */}
          <div className="flex-1 flex justify-center lg:justify-end">
            <div className="relative">
              {/* Placeholder for character image */}
              <div className="w-80 h-80 bg-gradient-to-br from-red-900 to-red-700 rounded-2xl shadow-2xl flex items-center justify-center">
                <div className="text-6xl">👹</div>
              </div>
              {/* Glow effect */}
              <div className="absolute inset-0 bg-gradient-to-br from-red-500/20 to-orange-500/20 rounded-2xl blur-xl"></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}