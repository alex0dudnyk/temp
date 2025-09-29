"use client"

import { useLanguage } from '@/lib/context/language-context'
import { getTranslation } from '@/lib/translations'

export const useTranslation = () => {
  const { language } = useLanguage()
  
  const t = (key: string, params?: Record<string, string | number>): string => {
    let translation = getTranslation(language, key)
    
    if (params) {
      Object.entries(params).forEach(([paramKey, paramValue]) => {
        translation = translation.replace(`{${paramKey}}`, String(paramValue))
      })
    }
    
    return translation
  }
  
  return { t, language }
}
