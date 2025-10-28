import { placeOrder } from "@/lib/data/cart"
import { NextResponse } from "next/server"

export async function POST(
  _req: Request,
  { params }: { params: { cart_id: string } }
) {
  const { cart_id } = await params

  if (!cart_id) {
    return NextResponse.json({ error: "Missing cart_id" }, { status: 400 })
  }

  try {
    const response = await placeOrder(cart_id, true)
    if ((response as any)?.type === "cart") {
      return NextResponse.json(
        { error: (response as any)?.error?.message || "Order not completed" },
        { status: 409 }
      )
    }
    return NextResponse.json({ orderId: (response as any).order.id })
  } catch (e: any) {
    return NextResponse.json(
      { error: e?.message || "Failed to complete" },
      { status: 500 }
    )
  }
}
