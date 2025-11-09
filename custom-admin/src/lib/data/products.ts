"use server"

import { sdk } from "@/lib/config"
import { AdminProduct } from "@medusajs/types"
import { getAllHeaders } from "./cookies"

export const getProducts = async (params: {
  limit?: number
  offset?: number
  q?: string
}): Promise<{ products: AdminProduct[]; count: number }> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      throw new Error("Not authenticated")
    }

    const searchParams = new URLSearchParams()
    searchParams.set("fields", "title,thumbnail,*variants,*variants.prices,*images")
    searchParams.set("limit", String(params.limit || 20))
    searchParams.set("offset", String(params.offset || 0))
    if (params.q) searchParams.set("q", params.q)

    const response: any = await sdk.client.fetch(
      `/store/vendor/products?${searchParams.toString()}`,
      {
        method: "GET",
        headers,
        cache: "no-store",
      }
    )

    return {
      products: (response?.products || []) as AdminProduct[],
      count: response?.count || 0,
    }
  } catch (error) {
    console.error("Error fetching products:", error)
    throw error
  }
}

export const getProduct = async (
  productId: string
): Promise<AdminProduct | null> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      throw new Error("Not authenticated")
    }

    const response: any = await sdk.client.fetch(
      `/store/vendor/products/${productId}`,
      {
        method: "GET",
        headers,
        cache: "no-store",
      }
    )

    return (response?.product || null) as AdminProduct | null
  } catch (error) {
    console.error("Error fetching product:", error)
    return null
  }
}
