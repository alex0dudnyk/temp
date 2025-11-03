"use client"

import React, { createContext, useContext, useState, useEffect } from "react"

// helpers that encapsulate interaction with the `vanilla-cookieconsent` library
import {
  getUserCookies,
  showCookiesConsentPopup,
  isConsentCookieActive,
  hasUserConsentFor,
} from "@/lib/cookies/consent"



interface CookieConsentContextType {
  /** Parsed cookie value or null when user hasn't made a choice yet */
  consent: any | null
  /** Update consent reactively from outside (e.g. CookieConsent callbacks) */
  setConsent: (cookie: any | null) => void
  
  /** Open preferences modal directly */
  showPreferencesPopup: () => void
  /** Check if user has consent for specific categories and services */
  hasUserConsentForCategories: (categoriesToCheck: string[], servicesToCheck: string[]) => boolean
  /** Withdraw consent for all non-necessary categories */
  withdrawAllCategories: () => void
}

const defaultCookieConsentContext: CookieConsentContextType = {
  consent: null,
  setConsent: () => {},
  showPreferencesPopup: () => {},
  hasUserConsentForCategories: () => false,
  withdrawAllCategories: () => {},
}

const CookieConsentContext = createContext<CookieConsentContextType>(defaultCookieConsentContext)

export const useCookieConsent = () => {
  return useContext(CookieConsentContext)
}

interface CookieConsentProviderProps {
  children: React.ReactNode
}

export const CookieConsentProvider: React.FC<CookieConsentProviderProps> = ({ children }) => {
  const [consent, setConsent] = useState<any | null>(null)
  const [isPopupVisible, setIsPopupVisible] = useState(false)
  // Hold reference to the dynamically imported vanilla-cookieconsent module
  const [cookieConsentApi, setCookieConsentApi] = useState<any | null>(null)

  // Load stored consent (if any) on mount, else trigger banner
  useEffect(() => {
    const init = async () => {
      const module = await import("vanilla-cookieconsent")
      setCookieConsentApi(module)
      const stored = getUserCookies()
      
      if (stored && isConsentCookieActive()) {
        setConsent(stored)
      } else {
        showCookiesConsentPopup()
        setIsPopupVisible(true)
      }
    }
  
    init()
  }, [])
  

  const [initialized, setInitialized] = useState(false)

  const ensureInit = () => {
    if (!initialized) {
      showCookiesConsentPopup()
      setInitialized(true)
    }
  }

  const showPreferencesPopup = () => {
    ensureInit()
    if (cookieConsentApi && typeof cookieConsentApi.showPreferences === 'function') {
      cookieConsentApi.showPreferences()
    }
  }

  const hidePreferencesPopup = () => {
    ensureInit()
    if (cookieConsentApi && typeof cookieConsentApi.hidePreferences === 'function') {
      cookieConsentApi.hidePreferences();
    }
  }

  // Accept only necessary cookies (withdraw all others)
  const withdrawAllCategories = () => {
    ensureInit()
    if (cookieConsentApi && typeof cookieConsentApi.acceptCategory === 'function') {
      cookieConsentApi.acceptCategory([])
      // refresh local consent state
      const updated = getUserCookies()
      setConsent(updated)
    }
  }

  // Global listener for custom withdraw-consent buttons
  // Because we can't API References in the config, we need to use a global listener.
  useEffect(() => {
    const handler = (e: Event) => {
      const el = e.target as HTMLElement | null
      if (el?.classList?.contains('cm_button_withdraw_consent')) {
        withdrawAllCategories()
        hidePreferencesPopup();
      }
    }
    document.addEventListener('click', handler)
    return () => {
      document.removeEventListener('click', handler)
    }
  }, [cookieConsentApi])

  const hasUserConsentForCategories = (
    categoriesToCheck: string[] = [],
    servicesToCheck: string[] = [],
  ): boolean => {
    return hasUserConsentFor(categoriesToCheck, servicesToCheck)
  }

  return (
    <CookieConsentContext.Provider value={{ consent, setConsent, showPreferencesPopup, hasUserConsentForCategories, withdrawAllCategories }}>
      {children}
    </CookieConsentContext.Provider>
  )
}
