"use client"

import { useTranslation } from "@/lib/hooks/use-translation"
import Thumbnail from "./index"

type ThumbnailClientProps = {
  thumbnail?: string | null
  images?: any[] | null
  size?: "small" | "medium" | "large" | "full" | "square"
  isFeatured?: boolean
  className?: string
  type?: "preview" | "full"
  "data-testid"?: string
}

const ThumbnailClient: React.FC<ThumbnailClientProps> = (props) => {
  const { t } = useTranslation()
  
  return <Thumbnail {...props} altText={t('thumbnail')} />
}

export default ThumbnailClient
