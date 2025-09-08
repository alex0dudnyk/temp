"use client"

import React, { createContext, useContext, useEffect, useState } from 'react'

export type Theme = 'fifa' | 'wow'

interface ThemeContextType {
  theme: Theme
  setTheme: (theme: Theme) => void
  getThemeByCollection: (collectionTitle: string) => Theme
}

const ThemeContext = createContext<ThemeContextType | undefined>(undefined)

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setTheme] = useState<Theme>(() => {
    if (typeof window !== 'undefined') {
      const savedTheme = localStorage.getItem('theme') as Theme
      return savedTheme || 'fifa'
    }
    return 'fifa'
  })

  const getThemeByCollection = (collectionTitle: string): Theme => {
    const lowerTitle = collectionTitle.toLowerCase()
    if (lowerTitle.includes('fifa')) {
      return 'fifa'
    }
    return 'wow' 
  }
  useEffect(() => {
    const root = document.documentElement
    
    if (theme === 'fifa') {
      root.setAttribute('data-theme', 'fifa')
      root.classList.remove('wow-theme')
      root.classList.add('fifa-theme')
    } else {
      root.setAttribute('data-theme', 'wow')
      root.classList.remove('fifa-theme')
      root.classList.add('wow-theme')
    }
    if (typeof window !== 'undefined') {
      localStorage.setItem('theme', theme)
    }
  }, [theme])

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
