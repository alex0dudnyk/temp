"use client"

import React, { createContext, useContext, useEffect, useState } from "react"

export type Theme = "fc" | "fifa" | "wow"

type ThemeColors = {
  header: string
  headerBorder: string
  bg: string
  text: string
  textMuted: string
  disabled: string
  primary: string
  primaryLighter?: string
  accent?: string
  cardBg?: string
  cardBorder?: string
  accentLight?: string
  accentMedium?: string
  accentDimmed?: string
  accentDark?: string
}

const fifa_colors: ThemeColors = {
  header: "#FFFFFF",
  headerBorder: "#B3B3B3",
  bg: "#E3F5F0",
  text: "#000000",
  textMuted: "#666666",
  disabled: "#B3B3B3",
  primary: "#05295e",
  primaryLighter: "#00667B",
  accent: "#66e39e",
  cardBg: "#F1FAF7",
  cardBorder: "#E5E7EB",
  accentLight: "#C1F2D8",
  accentMedium: "#A7F3D0",
  accentDimmed: "#33da7e",
  accentDark: "#00d05d",
}

const wow_colors: ThemeColors = {
  header: "#07172F",
  headerBorder: "#333333",
  bg: "#14223D",
  text: "#FFFFFF",
  textMuted: "#CCCCCC",
  disabled: "#aeaeae",
  primary: "#FFFFFF",
  primaryLighter: "#E0E7FF",
  accent: "#FFA600",
  cardBg: "#1E3A8A",
  cardBorder: "#3B82F6",
  accentLight: "#3B82F6",
  accentMedium: "#2563EB",
  accentDimmed: undefined,
  accentDark: "#1D4ED8",
}

const themeColors: Record<Theme, ThemeColors> = {
  fc: fifa_colors,
  fifa: fifa_colors,
  wow: wow_colors,
}

interface ThemeContextType {
  theme: Theme
  setTheme: (theme: Theme) => void
  getThemeByCollection: (collectionTitle: string) => Theme
  colors: ThemeColors
}

const ThemeContext = createContext<ThemeContextType | undefined>(undefined)

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setThemeState] = useState<Theme>(() => {
    // default used for initial SSR render; actual DOM attribute is synced in useEffect
    return "fifa"
  })

  useEffect(() => {
    try {
      const saved = localStorage.getItem("theme") as Theme | null
      if (saved && (saved === "fc" || saved === "fifa" || saved === "wow")) {
        setThemeState(saved)
      } else {
        // keep default "fifa" if nothing saved
        setThemeState("fifa")
      }
    } catch (e) {
      // ignore localStorage errors
    }
  }, [])

  useEffect(() => {
    try {
      const root = document.documentElement
      // Keep attribute name aligned with layout pre-hydration script (\`data-mode\`)
      root.setAttribute("data-mode", theme)

      // Keep CSS classes in sync
      if (theme === "fc" || theme === "fifa") {
        root.classList.remove("wow-theme")
        root.classList.add("fc-theme")
      } else {
        root.classList.remove("fc-theme")
        root.classList.add("wow-theme")
      }

      localStorage.setItem("theme", theme)
    } catch (e) {
      // ignore DOM/localStorage errors
    }
  }, [theme])

  const setTheme = (t: Theme) => {
    setThemeState(t)
    // localStorage and DOM are synced in the effect above
  }

  const getThemeByCollection = (collectionTitle: string): Theme => {
    const lowerTitle = collectionTitle.toLowerCase()
    if (lowerTitle.includes("fc")) return "fc"
    if (lowerTitle.includes("fifa")) return "fifa"
    return "wow"
  }

  const colors = themeColors[theme]

  return (
    <ThemeContext.Provider
      value={{ theme, setTheme, getThemeByCollection, colors }}
    >
      {children}
    </ThemeContext.Provider>
  )
}

export function useTheme() {
  const context = useContext(ThemeContext)
  if (!context) {
    throw new Error("useTheme must be used within a ThemeProvider")
  }
  return context
}
