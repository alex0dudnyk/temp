"use client"

import Button from "@/modules/common/components/button"
import { useParams, useRouter, useSearchParams } from "next/navigation"
import { useCallback, useEffect, useState } from "react"

export default function PaymentRetryPage() {
  const router = useRouter()
  const searchParams = useSearchParams()
  const { countryCode } = useParams<{ countryCode: string }>()
  const [checking, setChecking] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [cooldown, setCooldown] = useState(0)

  const cartId = (searchParams as any)?.get("cart_id") as string | null

  const checkStatus = useCallback(async () => {
    if (!cartId) return
    setChecking(true)
    try {
      const res = await fetch(`/api/payment-status/${cartId}`, {
        cache: "no-store",
      })
      const json = await res.json()
      if (!res.ok) throw new Error(json?.error || "Failed to check status")

      if (json.authorized) {
        const order = await fetch(`/api/complete-order/${cartId}`, {
          method: "POST",
        })
        const out = await order.json()
        if (order.ok) {
          router.replace(`/${countryCode}/order/confirmed/${out.orderId}`)
          return
        }
        setError(out.error || "Order completion failed. Will retry.")
      } else {
        setError(null)
      }
    } catch (e: any) {
      setError(e?.message || "Unexpected error")
    } finally {
      setChecking(false)
      setCooldown(5)
    }
  }, [cartId, router, countryCode])

  // Automatic retries removed; user can retry manually

  useEffect(() => {
    if (cooldown <= 0) return
    const id = setInterval(() => {
      setCooldown((v) => (v > 0 ? v - 1 : 0))
    }, 1000)
    return () => clearInterval(id)
  }, [cooldown])

  if (!cartId) {
    return
  }

  return !cartId ? (
    <div className="h-[600px] inset-0 flex flex-col items-center justify-center gap-4 px-4">
      <p>Missing cart reference.</p>
      <Button onClick={() => router.replace(`/${countryCode}/cart`)}>
        Go to cart
      </Button>
    </div>
  ) : (
    <div className="h-[600px] inset-0 flex flex-col items-center justify-center gap-6 px-4">
      <div className="text-center max-w-lg">
        <h1 className="text-xl font-semibold mb-2">Payment pending</h1>
        <p className="text-sm text-ui-fg-muted">
          Your payment is being processed. This can take up to a couple of
          minutes. When you are ready, click{" "}
          <span className="font-medium">&quot;Retry now&quot;</span> to check the status
          and complete your order.
        </p>
      </div>
      {error && <p className="text-ui-fg-error text-sm">{error}</p>}
      <div className="flex gap-3">
        <Button
          onClick={checkStatus}
          isLoading={checking}
          disabled={checking || cooldown > 0}
          className="!text-[#fff]"
        >
          {cooldown > 0 ? `Retry in ${cooldown}s` : "Retry now"}
        </Button>
        <Button
          variant="secondary"
          onClick={() => router.replace(`/${countryCode}/cart`)}
        >
          Back to cart
        </Button>
      </div>
    </div>
  )
}
