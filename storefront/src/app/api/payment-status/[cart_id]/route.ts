import { getPaymentSessionStatus, retrieveCart } from "@/lib/data/cart"
import { NextResponse } from "next/server"

export async function GET(
  _req: Request,
  { params }: { params: { cart_id: string } }
) {
  const { cart_id } = await params

  if (!cart_id) {
    return NextResponse.json({ error: "Missing cart_id" }, { status: 400 })
  }

  const cart = await retrieveCart(cart_id)
  if (!cart) {
    return NextResponse.json({ error: "Cart not found" }, { status: 404 })
  }

  const { status, session } = await getPaymentSessionStatus(cart_id)

  return NextResponse.json({
    status,
    provider_id: session?.provider_id,
    authorized:
      cart.payment_collection?.status === "authorized" ||
      status === "authorized" ||
      status === "captured",
  })
}
