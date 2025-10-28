import { placeOrder } from "@/lib/data/cart"
import { getBaseURL } from "@/lib/util/env"
import { NextResponse } from "next/server"

export async function POST(
  request: Request,
  { params }: { params: { cart_id: string } }
) {
  const formData = await request.formData()

  const { respStatus, signature } = Object.fromEntries(formData)
  const { cart_id } = await params
  if (respStatus === "A") {
    try {
      const response = await placeOrder(cart_id, true)
      if (response.type === "cart") {
        return NextResponse.redirect(
          new URL(`/payment/retry?cart_id=${cart_id}`, getBaseURL())
        )
      }
      return NextResponse.redirect(
        new URL(`/order/confirmed/${response.order.id}`, getBaseURL())
      )
    } catch (error) {
      console.error(error)

      return NextResponse.redirect(
        new URL(`/payment/retry?cart_id=${cart_id}`, getBaseURL())
      )
    }
  } else {
    return NextResponse.redirect(
      new URL(`/payment/retry?cart_id=${cart_id}`, getBaseURL())
    )
  }
}
