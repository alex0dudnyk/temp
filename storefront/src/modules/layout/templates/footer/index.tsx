"use client"

import { Text } from "@medusajs/ui"
import { useTranslation } from "@/hooks/use-translation"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import { useTheme } from "@/lib/context/theme-context"
import Image from "next/image"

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
          <span className="text-base font-bold">Operated by SellMMO Group FZ LLE</span>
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
          <span className="text-base font-bold mb-[6px]">Legal & Compliance Links</span>
          <span className="underline">•	Terms of Service</span>
          <span className="underline">•	Refund, Dispute & Buyer Protection Policy</span>
          <span className="underline">•	Delivery & Fulfilment Policy</span>
          <span className="underline">•	Return & Warranty Policy</span>
          <span className="underline">•	Prohibited Items & Restricted Activities Policy</span>
          <span className="underline">•	AML & CFT Policy (Statement Version)</span>
          <span className="underline">•	Sanctions & Fraud Compliance Statement</span>
          <span className="underline whitespace-nowrap">•	Privacy & Cookie Policy (incl. Exhibit 1 – Cookie Notice)</span>
          <span className="underline">•	User Instructions</span>
          <span className="underline">•	Public FAQs</span>
        </div>

        <div className="flex flex-col gap-y-4">
          <span className="text-base font-bold">Cookies & Data Notice</span>
          <span className="underline">See our [Cookie Notice] for details.</span>
        </div>

        <div className="flex flex-col">
          <span className="text-base font-bold mb-[10px]">Contacts & Compliance Communication</span>
          <span className="mb-8">Email: support@sellmmo.com</span>
          <span className="text-base font-bold mb-[10px]">Payments processed by licensed PSPs</span>
          <div className="flex gap-x-[19px] items-center mb-8">
            <Image src="/visa.png" alt="Visa" width={49} height={16} />
            <Image src="/mastercard.png" alt="Mastercard" width={32} height={20} />
            <Image src="/paytabs.png" alt="Visa" width={80} height={24} />
            <Image src="/applepay.png" alt="Mastercard" width={48} height={20} />
            <Image src="/googlepay.png" alt="Mastercard" width={48} height={20} />
          </div>
          <span className="underline mb-8">See Prohibited Items & Restricted Activities Policy</span>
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
