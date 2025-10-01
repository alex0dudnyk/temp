"use client"

import React, { createContext, useContext, useEffect, useState } from 'react'

export type Theme = 'fc' | 'fifa' | 'wow'

interface ThemeContextType {
  theme: Theme | null
  setTheme: (theme: Theme) => void
  getThemeByCollection: (collectionTitle: string) => Theme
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
        setTheme('fc')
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

  return (
    <ThemeContext.Provider value={{ theme, setTheme, getThemeByCollection }}>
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
