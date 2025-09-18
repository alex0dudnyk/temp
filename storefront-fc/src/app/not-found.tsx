"use client"

import { ArrowUpRightMini } from "@medusajs/icons"
import { Text } from "@medusajs/ui"
import Link from "next/link"
import { useTranslation } from "@/lib/hooks/use-translation"

export default function NotFound() {
  const { t } = useTranslation()
  
  return (
    <div className="flex flex-col gap-4 items-center justify-center">
      <DocumentTitle titleKey="pageNotFoundTitle" />
      <h1 className="text-primary">{t('pageNotFound')}</h1>
      <Link
        className="flex gap-x-1 items-center group"
        href="/"
      >
        <Text className="text-primary">{t('goToFrontpage')}</Text>
        <ArrowUpRightMini
          className="group-hover:rotate-45 ease-in-out duration-150"
          color="var(--primary-text)"
        />
      </Link>
    </div>
  )
}
