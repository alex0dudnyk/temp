"use client"

import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import Image from "next/image"
import Link from "next/link"

export default function Footer() {
  const { t } = useTranslation()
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
          <Link target="_blank" href="/docs/TERMS OF SERVICE.pdf" className="underline">
            • Terms of Service
          </Link>
          <Link target="_blank" href="/docs/REFUND, DISPUTE & BUYER PROTECTION POLICY.pdf" className="underline">
            • Refund, Dispute & Buyer Protection Policy
          </Link>
          <Link target="_blank" href="/docs/DELIVERY & FULFILMENT POLICY.pdf" className="underline">
            • Delivery & Fulfilment Policy
          </Link>
          <Link target="_blank" href="/docs/RETURN & WARRANTY POLICY.pdf" className="underline">
            • Return & Warranty Policy
          </Link>
          <Link target="_blank" href="/docs/PROHIBITED ITEMS & RESTRICTED ACTIVITIES POLICY.pdf" className="underline">
            • Prohibited Items & Restricted Activities Policy
          </Link>
          <a href="#" className="underline">
            • AML & CFT Policy (Statement Version)
          </a>
          <Link target="_blank" href="/docs/SANCTIONS & FRAUD COMPLIANCE STATEMENT.pdf" className="underline">
            • Sanctions & Fraud Compliance Statement
          </Link>
          <LocalizedClientLink target="_blank" href="/privacy-policy" className="underline">
            • Privacy & Cookie Policy (incl. Exhibit 1 – Cookie Notice)
          </LocalizedClientLink>
          <a href="#" className="underline">
            • User Instructions
          </a>
          <LocalizedClientLink target="_blank" href="/faq" className="underline">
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

      {/*<div className="flex justify-between max-w-[1300px] py-8 mx-auto">*/}
      {/*  <Text className="text-[1.25rem]">*/}
      {/*    © {new Date().getFullYear()} Gaming Coins. {t('allRightsReserved')}*/}
      {/*  </Text>*/}

      {/*  <div className="right flex gap-4">*/}
      {/*    <LocalizedClientLink href="/privacy-policy" className="text-[1.25rem]">*/}
      {/*      Privacy Policy*/}
      {/*    </LocalizedClientLink>*/}

      {/*    <LocalizedClientLink href="/terms" className="text-[1.25rem]">*/}
      {/*      Terms of Service*/}
      {/*    </LocalizedClientLink>*/}
      {/*  </div>*/}
      {/*</div>*/}
    </footer>
  )
}
