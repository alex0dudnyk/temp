"use client"

import React, { useState, useRef, useEffect } from 'react'
import { useLanguage } from '@/lib/context/language-context'
import { useTranslation } from '@/hooks/use-translation'
import { useTheme } from "@/lib/context/theme-context"

const languages = [
  { code: 'en' as const, name: 'EN'},
  { code: 'uk' as const, name: 'UA'},
  { code: 'ar' as const, name: 'AR'},
]

export const LanguageSwitcher: React.FC = () => {
  const { language, setLanguage } = useLanguage()
  const { t } = useTranslation()
  const [isOpen, setIsOpen] = useState(false)
  const dropdownRef = useRef<HTMLDivElement>(null)
  const { colors } = useTheme()

  const currentLanguage = languages.find(lang => lang.code === language)

  const getOrderedLanguages = (selected: string) => {
    const selectedLang = languages.find(lang => lang.code === selected)
    const otherLangs = languages.filter(lang => lang.code !== selected)
    return selectedLang ? [selectedLang, ...otherLangs] : languages
  }

  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target as Node)) {
        setIsOpen(false)
      }
    }

    document.addEventListener('mousedown', handleClickOutside)
    return () => {
      document.removeEventListener('mousedown', handleClickOutside)
    }
  }, [])

  const handleLanguageChange = (langCode: typeof language) => {
    setLanguage(langCode)
    setIsOpen(false)
  }

  return (
    <div className="relative" ref={dropdownRef}>
      <button
        onClick={() => setIsOpen(!isOpen)} className="flex items-center gap-[10px]" aria-label={t('selectLanguage')}>
        <span className="text-xl font-medium">{currentLanguage?.name}</span>
        <svg
          className="w-4 h-4"
          viewBox="0 0 16 16"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path d="M14.3644 5.29246C14.1769 5.10499 13.9226 4.99968 13.6574 4.99968C13.3923 4.99968 13.138 5.10499 12.9504 5.29246L8.00044 10.2425L3.05044 5.29246C2.86184 5.1103 2.60924 5.00951 2.34704 5.01179C2.08484 5.01407 1.83403 5.11924 1.64862 5.30464C1.46321 5.49005 1.35805 5.74086 1.35577 6.00306C1.35349 6.26526 1.45428 6.51786 1.63644 6.70646L7.29344 12.3635C7.48097 12.5509 7.73528 12.6562 8.00044 12.6562C8.2656 12.6562 8.51991 12.5509 8.70744 12.3635L14.3644 6.70646C14.5519 6.51894 14.6572 6.26463 14.6572 5.99946C14.6572 5.7343 14.5519 5.47999 14.3644 5.29246Z" fill="black"/>
        </svg>

      </button>

      {isOpen && (
        <div
          className="absolute top-[-10px] left-[-10px] w-[72px] rounded-md shadow-xl z-50"
          style={{
            background: colors.header,
            color: colors.text
          }}
        >
          {getOrderedLanguages(language).map((lang) => (
            <button
              key={lang.code}
              onClick={() => handleLanguageChange(lang.code)}
              className={`w-full flex items-center text-center p-[10px] hover:bg-gray-50 transition-colors first:rounded-t-lg last:rounded-b-lg ${
                language === lang.code ? 'bg-blue-50 text-blue-600' : 'text-gray-700'
              }`}
            >
              <span className="text-xl font-medium">{lang.name}</span>
              {language === lang.code && (
                <svg
                  className={`w-4 h-4 ${language === "ar" ? "mr-auto" : "ml-auto"} rotate-180`}
                  viewBox="0 0 16 17"
                  fill="none"
                  xmlns="http://www.w3.org/2000/svg"
                >
                  <path d="M14.3644 5.29246C14.1769 5.10499 13.9226 4.99968 13.6574 4.99968C13.3923 4.99968 13.138 5.10499 12.9504 5.29246L8.00044 10.2425L3.05044 5.29246C2.86184 5.1103 2.60924 5.00951 2.34704 5.01179C2.08484 5.01407 1.83403 5.11924 1.64862 5.30464C1.46321 5.49005 1.35805 5.74086 1.35577 6.00306C1.35349 6.26526 1.45428 6.51786 1.63644 6.70646L7.29344 12.3635C7.48097 12.5509 7.73528 12.6562 8.00044 12.6562C8.2656 12.6562 8.51991 12.5509 8.70744 12.3635L14.3644 6.70646C14.5519 6.51894 14.6572 6.26463 14.6572 5.99946C14.6572 5.7343 14.5519 5.47999 14.3644 5.29246Z" fill="black"/>
                </svg>
              )}
            </button>
          ))}
        </div>
      )}
    </div>
  )
}
