import { CookieConsentProvider } from "@/lib/context/cookie-context"
import { LanguageProvider } from "@/lib/context/language-context"
import { ThemeProvider } from "@/lib/context/theme-context"
import { getBaseURL } from "@/lib/util/env"
import "@/styles/globals.css"
import "@fontsource/manrope/400.css"
import "@fontsource/manrope/500.css"
import "@fontsource/manrope/600.css"
import "@fontsource/manrope/700.css"
import { Toaster } from "@medusajs/ui"
import { Analytics } from "@vercel/analytics/next"
import { Metadata } from "next"

export const metadata: Metadata = {
  metadataBase: new URL(getBaseURL()),
}

export default function RootLayout(props: { children: React.ReactNode }) {
  return (
    <html lang="en" data-mode="fifa" className="fc-theme">
      <body>
        <LanguageProvider>
          <ThemeProvider>
            <CookieConsentProvider>
              <main className="relative">{props.children}</main>
              <Toaster className="z-[99999]" position="bottom-left" />
              <Analytics />
            </CookieConsentProvider>
          </ThemeProvider>
        </LanguageProvider>
      </body>
    </html>
  )
}
