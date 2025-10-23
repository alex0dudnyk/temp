"use client"

import React, { createContext, useContext, useEffect, useState } from 'react'
import { undefined } from "zod"

export type Theme = 'fc' | 'fifa' | 'wow'

const fifa_colors = {
  header: '#FFFFFF',
  headerBorder: '#B3B3B3',
  bg: '#E3F5F0',
  text: '#000000',
  textMuted: '#666666',
  disabled: '#B3B3B3',
  primary: '#05295e',
  primaryLighter: '#00667B',
  accent: '#66e39e',
  cardBg: '#F1FAF7',
  cardBorder: '#E5E7EB',
  accentLight: '#C1F2D8',
  accentMedium: '#A7F3D0',
  accentDimmed: '#33da7e',
  accentDark: '#00d05d',
}

const wow_colors = {
  header: '#07172F',
  headerBorder: '#333333',
  bg: '#14223D',
  text: '#FFFFFF',
  textMuted: '#CCCCCC',
  disabled: '#aeaeae',
  primary: '#FFFFFF',
  primaryLighter: '#E0E7FF',
  accent: '#FFA600',
  cardBg: '#1E3A8A',
  cardBorder: '#3B82F6',
  accentLight: '#3B82F6',
  accentMedium: '#2563EB',
  accentDimmed: undefined,
  accentDark: '#1D4ED8',
}

const themeColors = {
  fc: fifa_colors,
  fifa: fifa_colors,
  wow: wow_colors,
}

interface ThemeContextType {
  theme: Theme | null
  setTheme: (theme: Theme) => void
  getThemeByCollection: (collectionTitle: string) => Theme
  colors: typeof themeColors[Theme]
}

const ThemeContext = createContext<ThemeContextType | undefined>(undefined)

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setTheme] = useState<Theme | null>(null)
  const [isClient, setIsClient] = useState(false)

  useEffect(() => {
    setIsClient(true)
    if (typeof window !== 'undefined') {
      const savedTheme = localStorage.getItem('theme') as Theme
      if (savedTheme) {
        setTheme(savedTheme)
      } else {
        setTheme('fifa')
      }
    }
  }, [])

  const getThemeByCollection = (collectionTitle: string): Theme => {
    const lowerTitle = collectionTitle.toLowerCase()
    if (lowerTitle.includes('fc')) {
      return 'fc'
    }
    if (lowerTitle.includes('fifa')) {
      return 'fifa'
    }
    return 'wow'
  }
  useEffect(() => {
    if (!isClient) return

    const root = document.documentElement

    if (theme === 'fc' || theme === 'fifa') {
      root.setAttribute('data-theme', 'fc')
      root.classList.remove('wow-theme')
      root.classList.add('fc-theme')
    } else {
      root.setAttribute('data-theme', 'wow')
      root.classList.remove('fc-theme')
      root.classList.add('wow-theme')
    }

    if (theme) {
      localStorage.setItem('theme', theme)
    }
  }, [theme, isClient])

  const colors = theme ? themeColors[theme] : themeColors.fc

  return (
    <ThemeContext.Provider value={{ theme, setTheme, getThemeByCollection, colors }}>
      {children}
    </ThemeContext.Provider>
  )
}

export function useTheme() {
  const context = useContext(ThemeContext)
  if (context === undefined) {
    throw new Error('useTheme must be used within a ThemeProvider')
  }
  return context
}
