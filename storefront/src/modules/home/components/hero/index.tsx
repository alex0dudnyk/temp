"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"

export default function Hero() {
  const { theme } = useTheme()
  const { t } = useTranslation()

  const currentTheme = theme || "fc"

  const getCollectionInfo = () => {
    if (currentTheme === "wow") {
      return {
        title: t("worldOfWarcraft"),
        description: t("wowGoldDescription"),
      }
    } else if (currentTheme === "fifa") {
      return {
        title: t("fifa"),
        description: t("fifaPointsDescription"),
      }
    } else {
      return {
        title: t("eaSportsFC"),
        description: t("fcCoinsDescription"),
      }
    }
  }

  const collectionInfo = getCollectionInfo()

  return (
    <div className="relative overflow-hidden pt-[140px] h-[640px]">
      {/* Background image based on theme */}
      <div
        className="absolute inset-0 bg-cover bg-center bg-no-repeat"
        style={{
          backgroundImage: `url(${
            theme === "wow"
              ? "/hero-background-wow.jpg"
              : "/hero-background-fifa.jpg"
          })`,
        }}
      ></div>
      {/* Overlay for better text readability */}
      <div className="absolute inset-0 bg-black/30"></div>

      <div className="relative mx-auto max-w-7xl px-4 sm:px-6 lg:px-8 mt-8 mb-60">
        <div className="flex flex-col lg:flex-row gap-[40px]">
          {/* Left side - Image */}
          <div className="flex justify-center lg:justify-start">
            <div className="relative">
              {theme === "wow" ? (
                <div className="ml-[40px] w-[200px] h-[200px] rounded-2xl shadow-2xl overflow-hidden">
                  <img
                    src="/avatar_wow.jpg"
                    alt="WOW Demon"
                    className="w-full h-full object-cover"
                  />
                </div>
              ) : (
                <div className="ml-[40px] w-[200px] h-[200px] rounded-2xl shadow-2xl overflow-hidden">
                  <img
                    src="/avatar_fifa.jpg"
                    alt="FC Player"
                    className="w-full h-full object-cover"
                  />
                </div>
              )}
            </div>
          </div>

          {/* Right side - Content */}
          <div className="flex-1 text-center lg:text-left">
            <div className="mt-[10px]">
              <h1
                className={`text-4xl sm:text-5xl lg:text-5xl font-bold mb-3 ${
                  // currentTheme === 'wow' ? 'text-yellow-400' : 'text-green-500'
                  "text-gray-50"
                }`}
              >
                {collectionInfo.title}
              </h1>
              <p className="text-xl text-gray-50 leading-relaxed">
                {collectionInfo.description}
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
