"use client"

import { Text } from "@medusajs/ui"
import { useTranslation } from "@/lib/hooks/use-translation"

export default function Footer() {
  const { t } = useTranslation()
  
  return (
    <footer>
      <div className="content-container flex justify-center flex-col w-fit">
        <Text className="text-small">
          © {new Date().getFullYear()} Gaming Coins. {t('allRightsReserved')}
        </Text>
      </div>
    </footer>
  )
}
