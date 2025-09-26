"use client"

import React from 'react'
import { useTranslation } from '@/lib/hooks/use-translation'
import { useLanguage } from '@/lib/context/language-context'
import ActiveNavLink from "@/modules/layout/components/active-nav-link"
import { LanguageSwitcher } from "@/modules/layout/components/language-switcher"
import InstagramIcon from "@/modules/common/icons/instagram"
import TikTokIcon from "@/modules/common/icons/tiktok"
import TwitchIcon from "@/modules/common/icons/twitch"
import DiscordIcon from "@/modules/common/icons/discord"

interface NavClientProps {
  customer: any
  cart: any
  children?: React.ReactNode
}

export const NavClient: React.FC<NavClientProps> = ({ customer, cart, children }) => {
  const { t } = useTranslation()
  const { isRTL } = useLanguage()

  return (
    <div className="fixed top-0 left-0 right-0 z-50 p-4">
      <header className="header-container">
        <div className={`flex items-center justify-between ${isRTL ? 'flex-row-reverse' : ''}`}>
          {/* Logo */}
          <span className="text-xl font-bold logo-text black">Gaming coins</span>
          
          {/* Language Selector */}
          <div className="language-selector-container">
            <LanguageSwitcher />
          </div>
          
          {/* Navigation */}
          <nav className={`flex items-center space-x-8 ${isRTL ? 'space-x-reverse' : ''}`}>
            <ActiveNavLink href="/" className="home-link">
              {t('home')}
            </ActiveNavLink>
            <button className="nav-link black-inactive">
              {t('about')}
            </button>
            <button className="nav-link black-inactive">
              {t('faq')}
            </button>
          </nav>

          {/* Right side - Social icons and account/cart */}
          <div className={`flex items-center space-x-6 ${isRTL ? 'space-x-reverse' : ''}`}>
            <div className={`flex items-center space-x-4 social-icons ${isRTL ? 'space-x-reverse' : ''}`}>
              <button className="hover:opacity-100">
                <InstagramIcon className="social-icon" />
              </button>
              <button className="hover:opacity-100">
                <TikTokIcon className="social-icon" />
              </button>
              <button className="hover:opacity-100">
                <TwitchIcon className="social-icon" />
              </button>
              <button className="hover:opacity-100">
                <DiscordIcon className="social-icon" />
              </button>
            </div>

            <div className={`flex items-center space-x-4 ${isRTL ? 'space-x-reverse' : ''}`}>
              {children}
            </div>
          </div>
        </div>
      </header>
    </div>
  )
}

