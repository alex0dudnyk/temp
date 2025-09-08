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
    // Try to get theme from localStorage, fallback to 'wow'
    if (typeof window !== 'undefined') {
      const savedTheme = localStorage.getItem('theme') as Theme
      return savedTheme || 'wow'
    }
    return 'wow'
  })

  // Function to determine theme based on collection title
  const getThemeByCollection = (collectionTitle: string): Theme => {
    const lowerTitle = collectionTitle.toLowerCase()
    if (lowerTitle.includes('fifa')) {
      return 'fifa'
    }
    return 'wow' // Default to WOW theme for other collections
  }

  // Apply theme to document and save to localStorage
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
    
    // Save theme to localStorage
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
