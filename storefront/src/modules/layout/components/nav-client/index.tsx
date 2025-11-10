"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useLanguage } from "@/lib/context/language-context"
import { useTheme } from "@/lib/context/theme-context"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import ActiveNavLink from "@/modules/layout/components/active-nav-link"
import { LanguageSwitcher } from "@/modules/layout/components/language-switcher"
import React, { useMemo } from "react"

interface SocialLinks {
  sales_channel_id: string
  discord: string | null
  telegram: string | null
  tiktok: string | null
  youtube: string | null
  twitch: string | null
  instagram: string | null
}

interface NavClientProps {
  customer: any
  cart: any
  socialLinks: SocialLinks | null
  children?: React.ReactNode
}

const isValidUrl = (url: string | null): boolean => {
  if (!url) return false

  try {
    const parsedUrl = new URL(url)
    return parsedUrl.protocol === "http:" || parsedUrl.protocol === "https:"
  } catch {
    return false
  }
}

export const NavClient: React.FC<NavClientProps> = ({
  customer,
  cart,
  socialLinks,
  children,
}) => {
  const { t } = useTranslation()
  const { language, isRTL } = useLanguage()
  const { colors } = useTheme()

  const flexDirection = isRTL ? "row-reverse" : undefined

  const validSocialLinks = useMemo(() => {
    if (!socialLinks) return []

    const links: Array<{ key: string; url: string }> = []

    Object.keys(SOCIAL_ICONS).forEach((key) => {
      const url = socialLinks[key as keyof SocialLinks]
      if (isValidUrl(url) && SOCIAL_ICONS[key] !== null) {
        links.push({ key, url: url! })
      }
    })

    return links
  }, [socialLinks])

  return (
    <div className="fixed w-full z-50 p-8 hidden lg:block">
      <header
        className={`max-w-[1300px] h-20 mx-auto header-container rounded-[20px] border flex justify-between items-center px-[30px] ${flexDirection}`}
        style={{
          backgroundColor: colors.header,
          color: colors.text,
          borderColor: colors.accent,
        }}
      >
        <LocalizedClientLink
          href="/"
          className="text-[32px] font-bold logo-text"
        >
          Gaming coins
        </LocalizedClientLink>

        <nav
          className={`flex items-center ${
            language === "en" ? "gap-20" : "gap-12"
          } text-xl ${flexDirection}`}
        >
          <ActiveNavLink href="/" className="nav-link">
            {t("home")}
          </ActiveNavLink>
          <ActiveNavLink href="/faq" className="nav-link">
            {t("faq")}
          </ActiveNavLink>
        </nav>

        <div className={`flex items-center gap-[30px] ${flexDirection}`}>
          {validSocialLinks.length > 0 && (
            <>
              <div
                className={`flex items-center gap-5 social-icons ${flexDirection}`}
              >
                {validSocialLinks.map(({ key, url }) => (
                  <a
                    key={key}
                    href={url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="hover:opacity-100"
                  >
                    {SOCIAL_ICONS[key]}
                  </a>
                ))}
              </div>

              <div
                className="h-[30px] w-[1px] border-r opacity-10"
                style={{ borderColor: colors.text }}
              />
            </>
          )}

          <div className={`flex items-center gap-5 ${flexDirection}`}>
            <LanguageSwitcher />
            {children}
          </div>
        </div>
      </header>
    </div>
  )
}

const SOCIAL_ICONS: Record<string, React.ReactNode | null> = {
  instagram: (
    <svg
      width="24"
      height="24"
      viewBox="0 0 24 24"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
    >
      <path
        d="M7.8 2H16.2C19.4 2 22 4.6 22 7.8V16.2C22 17.7383 21.3889 19.2135 20.3012 20.3012C19.2135 21.3889 17.7383 22 16.2 22H7.8C4.6 22 2 19.4 2 16.2V7.8C2 6.26174 2.61107 4.78649 3.69878 3.69878C4.78649 2.61107 6.26174 2 7.8 2ZM7.6 4C6.64522 4 5.72955 4.37928 5.05442 5.05442C4.37928 5.72955 4 6.64522 4 7.6V16.4C4 18.39 5.61 20 7.6 20H16.4C17.3548 20 18.2705 19.6207 18.9456 18.9456C19.6207 18.2705 20 17.3548 20 16.4V7.6C20 5.61 18.39 4 16.4 4H7.6ZM17.25 5.5C17.5815 5.5 17.8995 5.6317 18.1339 5.86612C18.3683 6.10054 18.5 6.41848 18.5 6.75C18.5 7.08152 18.3683 7.39946 18.1339 7.63388C17.8995 7.8683 17.5815 8 17.25 8C16.9185 8 16.6005 7.8683 16.3661 7.63388C16.1317 7.39946 16 7.08152 16 6.75C16 6.41848 16.1317 6.10054 16.3661 5.86612C16.6005 5.6317 16.9185 5.5 17.25 5.5ZM12 7C13.3261 7 14.5979 7.52678 15.5355 8.46447C16.4732 9.40215 17 10.6739 17 12C17 13.3261 16.4732 14.5979 15.5355 15.5355C14.5979 16.4732 13.3261 17 12 17C10.6739 17 9.40215 16.4732 8.46447 15.5355C7.52678 14.5979 7 13.3261 7 12C7 10.6739 7.52678 9.40215 8.46447 8.46447C9.40215 7.52678 10.6739 7 12 7ZM12 9C11.2044 9 10.4413 9.31607 9.87868 9.87868C9.31607 10.4413 9 11.2044 9 12C9 12.7956 9.31607 13.5587 9.87868 14.1213C10.4413 14.6839 11.2044 15 12 15C12.7956 15 13.5587 14.6839 14.1213 14.1213C14.6839 13.5587 15 12.7956 15 12C15 11.2044 14.6839 10.4413 14.1213 9.87868C13.5587 9.31607 12.7956 9 12 9Z"
        fill="black"
      />
    </svg>
  ),
  tiktok: (
    <svg
      width="24"
      height="24"
      viewBox="0 0 24 24"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
    >
      <path
        d="M20.1998 10.1C20.1998 10.32 20.0198 10.501 19.7998 10.49C18.6244 10.4311 17.4764 10.1135 16.4378 9.56C16.1568 9.41 15.7998 9.605 15.7998 9.924V15.5C15.7997 16.6696 15.4578 17.8137 14.8161 18.7916C14.1744 19.7695 13.2608 20.5385 12.1878 21.004C11.1148 21.4695 9.92913 21.6112 8.77663 21.4118C7.62413 21.2123 6.55505 20.6803 5.7009 19.8813C4.84674 19.0823 4.24475 18.051 3.96897 16.9144C3.69319 15.7777 3.75565 14.5852 4.14865 13.4836C4.54166 12.382 5.24808 11.4192 6.18103 10.7138C7.11398 10.0083 8.23277 9.59098 9.39981 9.513C9.45196 9.51024 9.50412 9.51826 9.55304 9.53656C9.60195 9.55486 9.64657 9.58305 9.68411 9.61937C9.72164 9.65568 9.75129 9.69934 9.77119 9.74763C9.7911 9.79591 9.80084 9.84778 9.79981 9.9V12.7C9.79981 12.92 9.61981 13.097 9.40181 13.133C8.95049 13.2089 8.53028 13.4122 8.19073 13.7191C7.85117 14.0259 7.60642 14.4234 7.48533 14.8648C7.36425 15.3061 7.37187 15.7729 7.50731 16.21C7.64275 16.6472 7.90035 17.0365 8.24975 17.3321C8.59915 17.6276 9.02577 17.8172 9.47933 17.8783C9.93288 17.9394 10.3944 17.8695 10.8096 17.677C11.2248 17.4844 11.5762 17.1772 11.8226 16.7915C12.0689 16.4057 12.1998 15.9577 12.1998 15.5V2.9C12.1998 2.79391 12.2419 2.69217 12.317 2.61716C12.392 2.54214 12.4937 2.5 12.5998 2.5H15.3998C15.5068 2.50273 15.6088 2.54522 15.6861 2.61919C15.7634 2.69315 15.8104 2.79328 15.8178 2.9C15.9113 3.92472 16.361 4.88426 17.0887 5.61177C17.8164 6.33928 18.7761 6.78874 19.8008 6.882C20.0208 6.902 20.2008 7.079 20.2008 7.3L20.1998 10.1Z"
        stroke="black"
        strokeWidth="1.5"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  ),
  telegram: null,
  twitch: (
    <svg
      width="24"
      height="24"
      viewBox="0 0 24 24"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
    >
      <path
        d="M11.6397 5.93H13.0697V10.21H11.6397M15.5697 5.93H16.9997V10.21H15.5697M6.99969 2L3.42969 5.57V18.43H7.70969V22L11.2897 18.43H14.1397L20.5697 12V2M19.1397 11.29L16.2897 14.14H13.4297L10.9297 16.64V14.14H7.70969V3.43H19.1397V11.29Z"
        fill="black"
      />
    </svg>
  ),
  discord: (
    <svg
      width="24"
      height="24"
      viewBox="0 0 24 24"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
    >
      <path
        d="M8.52045 13.8458C7.48045 13.8458 6.63245 12.9008 6.63245 11.7448C6.63245 10.5888 7.45945 9.64281 8.52145 9.64281C9.57145 9.64281 10.4314 10.5878 10.4104 11.7448C10.4104 12.9008 9.57145 13.8458 8.52045 13.8458ZM15.4945 13.8448C14.4545 13.8448 13.6045 12.8998 13.6045 11.7438C13.6045 10.5878 14.4335 9.64181 15.4945 9.64181C16.5445 9.64181 17.4045 10.5868 17.3845 11.7438C17.3845 12.8998 16.5555 13.8448 15.4945 13.8448ZM10.1255 4.32081L9.81745 3.75781L9.18345 3.86381C7.74676 4.10393 6.34846 4.53439 5.02545 5.14381L4.79745 5.24881L4.65545 5.45881C2.04245 9.31181 1.32545 13.1068 1.68045 16.8338L1.71945 17.2408L2.04945 17.4808C3.58655 18.6089 5.30346 19.4687 7.12745 20.0238L7.91745 20.2658L9.03045 17.5498C10.9405 18.0218 13.0604 18.0218 14.9694 17.5498L16.0765 20.2668L16.8664 20.0248C18.692 19.4711 20.4099 18.6104 21.9464 17.4798L22.2735 17.2418L22.3134 16.8398C22.7495 12.5198 21.6164 8.75681 19.3554 5.45581L19.2134 5.24781L18.9855 5.14381C17.6629 4.53692 16.2662 4.10656 14.8315 3.86381L14.2135 3.76081L13.8995 4.30281C13.8115 4.45281 13.7225 4.62281 13.6364 4.79581C12.5516 4.68461 11.4583 4.68461 10.3735 4.79581C10.2885 4.62581 10.2035 4.46181 10.1255 4.32081ZM6.71545 16.6098C6.91245 16.7238 7.12045 16.8358 7.32545 16.9378L6.87645 18.0338C5.66195 17.5913 4.50974 16.9937 3.44845 16.2558C3.22345 13.1178 3.86145 9.95081 6.01245 6.68581C6.92033 6.28634 7.86655 5.98043 8.83645 5.77281C8.89645 5.89781 8.95245 6.02081 8.99845 6.12881L9.27145 6.77181L9.96345 6.67081C11.3195 6.47203 12.6974 6.47203 14.0535 6.67081L14.7435 6.77081L15.0155 6.12881C15.0625 6.01681 15.1175 5.89481 15.1755 5.77281C16.1525 5.98281 17.0985 6.29281 18.0035 6.68781C19.8785 9.50781 20.8244 12.6538 20.5494 16.2548C19.4876 16.9932 18.3347 17.5912 17.1194 18.0338L16.6744 16.9388C16.8805 16.8368 17.0885 16.7248 17.2875 16.6098C17.7775 16.3278 18.3044 15.9758 18.6404 15.6398L17.3605 14.3598C17.1975 14.5238 16.8375 14.7798 16.3834 15.0418C15.9394 15.2978 15.4984 15.5048 15.2164 15.5978C13.2134 16.2608 10.7885 16.2608 8.78445 15.5978C8.50345 15.5048 8.06245 15.2978 7.61845 15.0418C7.16445 14.7808 6.80445 14.5238 6.64045 14.3598L5.36045 15.6398C5.69745 15.9758 6.22545 16.3278 6.71545 16.6098Z"
        fill="black"
      />
    </svg>
  ),
  youtube: null,
}
