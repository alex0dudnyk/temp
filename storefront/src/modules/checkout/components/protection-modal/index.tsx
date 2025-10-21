"use client"

import { useEffect, useState } from "react"
import LocalizedClientLink from "@/modules/common/components/localized-client-link";

enum STORAGE_KEYS {
    CHECKOUT_PROTECTION = "hasCheckoutProtection"
}

export const ProtectionModal = () => {
  const [open, setOpen] = useState(false)

  useEffect(() => {
    const hasSeenPopup = localStorage.getItem(STORAGE_KEYS.CHECKOUT_PROTECTION)
    if (!hasSeenPopup) {
      setOpen(true)
    }
  }, [])

  const handleClose = () => {
    localStorage.setItem(STORAGE_KEYS.CHECKOUT_PROTECTION, "true")
    setOpen(false)
  }

  if (!open) return null

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 backdrop-blur-sm">
      <div className="flex flex-col gap-y-[20px] bg-[#FFFFFF] rounded-2xl shadow-xl p-[60px] max-w-[550px] w-full text-center animate-fadeIn">
        <h2 className="font-bold text-[32px] text-lg text-[#05295E]">
          Your data is protected
        </h2>
        <p className="font-normal text-[20px] text-center text-[#000000] text-sm leading-relaxed">
          All your data is secure and not shared with third parties. Payments
          are processed through secure services.
        </p>
        <div className="flex justify-center gap-3 mt-[20px]">
          <LocalizedClientLink href={"/terms"}>
            <button
              className="px-[40px] py-[6px] border border-emerald-500 text-emerald-600 rounded-full hover:bg-emerald-50 transition"
            >
              Learn more
            </button>
          </LocalizedClientLink>

          <button
            onClick={handleClose}
            className="px-[40px] py-[6px] bg-[#00D05D] text-[#FFFFFF] rounded-full hover:opacity-90 transition"
          >
            Got it
          </button>
        </div>
      </div>
    </div>
  )
}
