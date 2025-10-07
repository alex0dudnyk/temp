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
          className={`w-4 h-4 transition-transform ${isOpen ? 'rotate-180' : ''}`}
          viewBox="0 0 16 16"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path d="M14.3644 5.29246C14.1769 5.10499 13.9226 4.99968 13.6574 4.99968C13.3923 4.99968 13.138 5.10499 12.9504 5.29246L8.00044 10.2425L3.05044 5.29246C2.86184 5.1103 2.60924 5.00951 2.34704 5.01179C2.08484 5.01407 1.83403 5.11924 1.64862 5.30464C1.46321 5.49005 1.35805 5.74086 1.35577 6.00306C1.35349 6.26526 1.45428 6.51786 1.63644 6.70646L7.29344 12.3635C7.48097 12.5509 7.73528 12.6562 8.00044 12.6562C8.2656 12.6562 8.51991 12.5509 8.70744 12.3635L14.3644 6.70646C14.5519 6.51894 14.6572 6.26463 14.6572 5.99946C14.6572 5.7343 14.5519 5.47999 14.3644 5.29246Z" fill="black"/>
        </svg>

      </button>

      {isOpen && (
        <div
          className="absolute top-full mt-1 w-[100px] rounded-md shadow-xl z-50 border"
          style={{ background: colors.header, color: colors.text, borderColor: colors.text }}
        >
          {languages.map((lang) => (
            <button
              key={lang.code}
              onClick={() => handleLanguageChange(lang.code)}
              className={`w-full flex items-center text-center py-2 px-3 hover:bg-gray-50 transition-colors first:rounded-t-lg last:rounded-b-lg ${
                language === lang.code ? 'bg-blue-50 text-blue-600' : 'text-gray-700'
              }`}
            >
              <span className="text-xl font-medium">{lang.name}</span>
              {language === lang.code && (
                <svg className="w-4 h-4 ml-auto" fill="currentColor" viewBox="0 0 20 20">
                  <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
                </svg>
              )}
            </button>
          ))}
        </div>
      )}
    </div>
  )
}
