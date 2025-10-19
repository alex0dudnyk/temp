"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useLanguage } from "@/lib/context/language-context"
import { useTheme } from "@/lib/context/theme-context"

export default function Hero() {
  const { theme } = useTheme()
  const { t } = useTranslation()
  const { isRTL } = useLanguage()

  const currentTheme = theme || "fc"
  const directionClass = isRTL ? "flex-row-reverse" : ""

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
    <div className="relative overflow-hidden pt-[175px] h-[640px]">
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

      <div className="relative mx-auto max-w-[1300px] px-4 sm:px-6 lg:px-0 mb-60">
        <div className={`flex flex-col lg:flex-row gap-0`}>
          {/* Left side - Image */}
          <div className="flex justify-center lg:justify-start">
            <div className="relative mx-[40px] w-[200px] h-[200px] rounded-2xl shadow-2xl overflow-hidden">
              <img
                src={theme === "wow" ? "/avatar_wow.jpg" : "/avatar_fifa.jpg"}
                alt={theme === "wow" ? "WOW Demon" : "FC Player"}
                className="w-full h-full object-cover"
              />
            </div>
          </div>

          {/* Right side - Content */}
          <div
            className={`flex-1 text-center ${
              isRTL ? "lg:text-right" : "lg:text-left"
            }`}
          >
            <div className="mt-[10px]">
              <h1
                className={`text-4xl sm:text-5xl lg:text-5xl font-bold mb-3 text-[white]`}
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
