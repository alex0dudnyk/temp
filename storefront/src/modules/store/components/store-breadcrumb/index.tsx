"use client"

import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import { useTranslation } from "@/hooks/use-translation"

const StoreBreadcrumbItem = ({
  title,
  handle,
}: {
  title: string
  handle?: string
}) => {
  return (
    <li className="text-neutral-500">
      <LocalizedClientLink
        className="hover:text-neutral-900"
        href={handle ? `${handle}` : "/store"}
      >
        {title}
      </LocalizedClientLink>
    </li>
  )
}

const StoreBreadcrumb = () => {
  const { t } = useTranslation()
  
  return (
    <ul className="flex items-center gap-x-3 text-sm">
      <StoreBreadcrumbItem title={t('products')} key="base" />
      <span className="text-neutral-500">{">"}</span>
      <StoreBreadcrumbItem title={t('allProducts')} handle="/store" />
    </ul>
  )
}

export default StoreBreadcrumb
