import { getBaseURL } from "@/lib/util/env"
import { Toaster } from "@medusajs/ui"
import { Analytics } from "@vercel/analytics/next"
import "@fontsource/manrope/400.css"
import "@fontsource/manrope/500.css"
import "@fontsource/manrope/600.css"
import "@fontsource/manrope/700.css"
import { Metadata } from "next"
import { ThemeProvider } from "@/lib/context/theme-context"
import { LanguageProvider } from "@/lib/context/language-context"
import "@/styles/globals.css"
import CookiesConsentPopup from "@/modules/cookies_consent_popup/componnets"
import { CookieConsentProvider } from "@/lib/context/cookie-context"

export const metadata: Metadata = {
  metadataBase: new URL(getBaseURL()),
}

export default function RootLayout(props: { children: React.ReactNode }) {
  return (
    <html lang="en" data-mode="light">
      <body>
        <LanguageProvider>
          <ThemeProvider>
            <CookieConsentProvider>
            <main className="relative">{props.children}</main>
            <Toaster className="z-[99999]" position="bottom-left" />
            <Analytics />
            <CookiesConsentPopup />
            </CookieConsentProvider>
          </ThemeProvider>
        </LanguageProvider>
      </body>
    </html>
  )
}
