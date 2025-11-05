"use client"

import React, { createContext, useContext, useState, useEffect } from "react"
import "vanilla-cookieconsent/dist/cookieconsent.css";
import "@/modules/cookies_consent_popup/componnets/cookiePopupStyles.css";

// helpers that encapsulate interaction with the `vanilla-cookieconsent` library
import {
  getUserCookies,
  showCookiesConsentPopup,
  isConsentCookieActive,
  hasUserConsentFor,
} from "@/lib/cookies/consent"
import getConfig from "@/modules/cookies_consent_popup/componnets/CookieConsentConfig"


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
  // Custom info popup
  openInfoPopup: () => void,
  closeInfoPopup: () => void,
}

const defaultCookieConsentContext: CookieConsentContextType = {
  consent: null,
  setConsent: () => {},
  showPreferencesPopup: () => {},
  hasUserConsentForCategories: () => false,
  withdrawAllCategories: () => {},
  openInfoPopup: () => {},
  closeInfoPopup: () => {},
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
  const [showInfoPopup, setShowInfoPopup] = useState(false)
  // Hold reference to the dynamically imported vanilla-cookieconsent module
  const [cookieConsentApi, setCookieConsentApi] = useState<any | null>(null)

  // Load stored consent (if any) on mount, else trigger banner
  useEffect(() => {
    const init = async () => {
      const module = await import("vanilla-cookieconsent")
      setCookieConsentApi(module)
      const stored = getUserCookies()

      const gpcActive = typeof navigator !== 'undefined' && (navigator as any).globalPrivacyControl === true;

      const cfg: any = getConfig(setConsent, openInfoPopup)
      if (gpcActive) {
        cfg.autoShow = false
      }
      if (typeof module.run === 'function') {
        module.run(cfg)
      }

      if (gpcActive && typeof module.acceptCategory === 'function') {
        module.acceptCategory([])
        const gpcConsent = getUserCookies()
        setConsent(gpcConsent)
      }

      if (stored && isConsentCookieActive()) {
        setConsent(stored)
      } else {
        showCookiesConsentPopup()
        setIsPopupVisible(true)
      }
      if (gpcActive) {
        setIsPopupVisible(false)
        hidePopup()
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

  const openInfoPopup = () => setShowInfoPopup(true)
  const closeInfoPopup = () => setShowInfoPopup(false)

  const hidePreferencesPopup = () => {
    ensureInit()
    if (cookieConsentApi && typeof cookieConsentApi.hidePreferences === 'function') {
      cookieConsentApi.hidePreferences();
    }
  }
  const hidePopup = () => {
    ensureInit()
    if (cookieConsentApi && typeof cookieConsentApi.hide === 'function') {
      cookieConsentApi.hide();
    }
    setIsPopupVisible(false)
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
  // const hasUserConsentForCategory = (
  //   category: string = ""
  // ): boolean => {
  //   if (cookieConsentApi && typeof cookieConsentApi.acceptCategory === 'function') {
  //     return cookieConsentApi.acceptedCategory(category)
  //   }
  //   return false
  // }

  return (
    <CookieConsentContext.Provider value={{ consent, setConsent, showPreferencesPopup, hasUserConsentForCategories, withdrawAllCategories, openInfoPopup, closeInfoPopup }}>
      {children}
      {showInfoPopup && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50">
          <div className="bg-white dark:bg-gray-800 rounded-lg p-8 max-w-lg w-full text-center">
            <p className="mb-6">We use cookies to improve your experience. You can manage your preferences in the settings.</p>
            <button className="px-4 py-2 bg-primary text-white rounded" onClick={closeInfoPopup}>Got it</button>
          </div>
        </div>
      )}
    </CookieConsentContext.Provider>
  )
}
