import { getBaseURL } from "@/lib/util/env"
import { Analytics } from "@vercel/analytics/next"
import { Metadata } from "next"
import { LanguageProvider } from "@/lib/context/language-context"
import "@/styles/globals.css"

export const metadata: Metadata = {
  metadataBase: new URL(getBaseURL()),
}

export default function RootLayout(props: { children: React.ReactNode }) {
  return (
    <html lang="en" data-mode="light">
      <body>
        <LanguageProvider>
          <main className="relative">{props.children}</main>
          <Analytics />
        </LanguageProvider>
      </body>
    </html>
  )
}
