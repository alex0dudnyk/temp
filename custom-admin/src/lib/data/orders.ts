"use server"

import { sdk } from "@/lib/config"
import { AdminOrder } from "@medusajs/types"
import { getAllHeaders } from "./cookies"

export const getOrders = async (params: {
  limit?: number
  offset?: number
  q?: string
}): Promise<{ orders: AdminOrder[]; count: number }> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      throw new Error("Not authenticated")
    }

    const searchParams = new URLSearchParams()
    searchParams.set(
      "fields",
      "total,currency_code,display_id,*customer,*payment_collections,*fulfillments,*items,*summary,created_at"
    )
    searchParams.set("limit", String(params.limit || 10))
    searchParams.set("offset", String(params.offset || 0))
    if (params.q) searchParams.set("q", params.q)

    const response: any = await sdk.client.fetch(
      `/store/vendor/orders?${searchParams.toString()}`,
      {
        method: "GET",
        headers,
        cache: "no-store",
      }
    )

    return {
      orders: (response?.orders || []) as AdminOrder[],
      count: response?.count || 0,
    }
  } catch (error) {
    console.error("Error fetching orders:", error)
    throw error
  }
}

export const getOrder = async (orderId: string): Promise<AdminOrder | null> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      throw new Error("Not authenticated")
    }

    const response: any = await sdk.client.fetch(
      `/store/vendor/orders/${orderId}`,
      {
        method: "GET",
        headers,
        cache: "no-store",
      }
    )

    return (response?.order || null) as AdminOrder | null
  } catch (error) {
    console.error("Error fetching order:", error)
    return null
  }
}
