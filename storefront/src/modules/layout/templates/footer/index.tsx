"use client"

import { Text } from "@medusajs/ui"
import { useTranslation } from "@/hooks/use-translation"

export default function Footer() {
  const { t } = useTranslation()
  
  return (
    <footer className="hidden lg:block">
      <div className="flex justify-between max-w-[1300px] py-8 mx-auto">
        <Text className="text-[1.25rem]">
          © {new Date().getFullYear()} Gaming Coins. {t('allRightsReserved')}
        </Text>

        <div className="right flex gap-4">
          <Text className="text-[1.25rem]">
            Privacy Policy
          </Text>

          <Text className="text-[1.25rem]">
            Terms of Service
          </Text>
        </div>
      </div>
    </footer>
  )
}
