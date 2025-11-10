"use client"

import { useTheme } from "@/lib/context/theme-context"
import { getDocumentUrl, legalDocuments } from "@/lib/data/legal-documents"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import Image from "next/image"
import Link from "next/link"

export default function Footer() {
  const { colors } = useTheme()

  return (
    <footer className="hidden lg:block border-t border-black/10">
      <div
        className="flex justify-between max-w-[1300px] py-8 mx-auto text-xs"
        style={{ color: colors.primary }}
      >
        <div className="flex flex-col gap-y-4 max-w-[269px]">
          <span className="text-base font-bold">
            Operated by SellMMO Group FZ LLE
          </span>
          <span>
            Fujairah Creative City Free Zone (UAE, License No. 14608/2019)
          </span>
          <span>Acting solely as Aggregator and Technical Facilitator.</span>
          <span>
            All funds are held and processed by licensed Payment Service
            Providers in accordance with applicable payment and escrow
            regulations.
          </span>
        </div>

        <div className="flex flex-col gap-y-[10px] max-w-[272px]">
          <span className="text-base font-bold mb-[6px]">
            Legal & Compliance Links
          </span>
          <LocalizedClientLink target="_blank" href="/terms" className="underline">
            • Terms of Service
          </LocalizedClientLink>

          {Object.entries(legalDocuments)
            .filter(([key]) => key !== "terms" && key !== "privacy")
            .map(([key, doc]) => (
              <Link
                key={key}
                target="_blank"
                href={getDocumentUrl(key)}
                className="underline"
              >
                • {doc.label}
              </Link>
            ))}

          <LocalizedClientLink target="_blank" href="/privacy-policy" className="underline">
            • Privacy & Cookie Policy (incl. Exhibit 1 – Cookie Notice)
          </LocalizedClientLink>
          <a href="#" className="underline">
            • User Instructions
          </a>
          <LocalizedClientLink
            target="_blank"
            href="/faq"
            className="underline"
          >
            • Public FAQs
          </LocalizedClientLink>
        </div>

        <div className="flex flex-col gap-y-4">
          <span className="text-base font-bold">Cookies & Data Notice</span>
          <span className="underline">
            <button type="button" data-cc="show-preferencesModal">
              See our [Cookie Notice] for details.
            </button>
          </span>
        </div>

        <div className="flex flex-col">
          <span className="text-base font-bold mb-[10px]">
            Contacts & Compliance Communication
          </span>
          <span className="mb-8">
            Email: <a href="mailto:support@sellmmo.com">support@sellmmo.com</a>
          </span>
          <span className="text-base font-bold mb-[10px]">
            Payments processed by licensed PSPs
          </span>
          <div className="flex gap-x-[19px] items-center mb-8">
            <Image src="/visa.png" alt="Visa" width={49} height={16} />
            <Image
              src="/mastercard.png"
              alt="Mastercard"
              width={32}
              height={20}
            />
            <Image src="/paytabs.png" alt="Visa" width={80} height={24} />
            <Image
              src="/applepay.png"
              alt="Mastercard"
              width={48}
              height={20}
            />
            <Image
              src="/googlepay.png"
              alt="Mastercard"
              width={48}
              height={20}
            />
          </div>
          <a href="" className="underline mb-8">
            See Prohibited Items & Restricted Activities Policy
          </a>
          <span>© SellMMO Group FZ LLE. All rights reserved</span>
        </div>
      </div>
    </footer>
  )
}
