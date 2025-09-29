import { en } from './en'
import { uk } from './uk'
import { ar } from './ar'

export type Language = 'en' | 'uk' | 'ar'

export const translations = {
  en,
  uk,
  ar,
}

export const getTranslation = (language: Language, key: string): string => {
  const translation = translations[language]
  const keys = key.split('.')
  let value: any = translation
  
  for (const k of keys) {
    if (value && typeof value === 'object' && k in value) {
      value = value[k]
    } else {
      // Fallback to English if key not found
      value = translations.en
      for (const fallbackKey of keys) {
        if (value && typeof value === 'object' && fallbackKey in value) {
          value = value[fallbackKey]
        } else {
          return key // Return key if not found in fallback
        }
      }
      break
    }
  }
  
  return typeof value === 'string' ? value : key
}