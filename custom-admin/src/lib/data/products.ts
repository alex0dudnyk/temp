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

export const getProductWithDetails = async (
  productId: string
): Promise<{
  product: AdminProduct | null
  hiddenProductIds: string[]
  oosProductIds: string[]
  hiddenVariantIds: string[]
  oosVariantIds: string[]
}> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      throw new Error("Not authenticated")
    }

    const response: any = await sdk.client.fetch(
      `/store/vendor/products/${productId}?fields=title,thumbnail,*variants,*variants.prices,*variants.options,*variants.metadata,*images,*options,*options.values,+metadata`,
      {
        method: "GET",
        headers,
        cache: "no-store",
      }
    )

    const variantIds: string[] = Array.isArray(response?.product?.variants)
      ? (response.product.variants as any[]).map((v: any) => v.id)
      : []

    const idsQuery = variantIds.length
      ? `${variantIds.map((id) => `variant_id[]=${encodeURIComponent(id)}`).join("&")}`
      : ""

    const [nonvisibleProducts, oosProducts, nonvisibleVariants, oosVariants]: any[] =
      await Promise.all([
        sdk.client.fetch(
          `/store/vendor/products/nonvisible?product_id=${productId}`,
          { method: "GET", headers, cache: "no-store" }
        ),
        sdk.client.fetch(
          `/store/vendor/products/outofstock?product_id=${productId}`,
          { method: "GET", headers, cache: "no-store" }
        ),
        sdk.client.fetch(
          `/store/vendor/variants/nonvisible?${idsQuery}`,
          { method: "GET", headers, cache: "no-store" }
        ),
        sdk.client.fetch(
          `/store/vendor/variants/outofstock?${idsQuery}`,
          { method: "GET", headers, cache: "no-store" }
        ),
      ])

    return {
      product: (response?.product || null) as AdminProduct | null,
      hiddenProductIds: nonvisibleProducts?.non_visible_product_ids || [],
      oosProductIds: oosProducts?.oos_product_ids || [],
      hiddenVariantIds: nonvisibleVariants?.non_visible_variant_ids || [],
      oosVariantIds: oosVariants?.oos_variant_ids || [],
    }
  } catch (error) {
    console.error("Error fetching product with details:", error)
    return {
      product: null,
      hiddenProductIds: [],
      oosProductIds: [],
      hiddenVariantIds: [],
      oosVariantIds: [],
    }
  }
}

export const updateProductMetadata = async (
  productId: string,
  key: "OutOfStock" | "NotVisible",
  value: boolean
): Promise<{ success: boolean; error?: string }> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      return { success: false, error: "Not authenticated" }
    }

    const endpoint =
      key === "NotVisible"
        ? `/store/vendor/products/${productId}/nonvisible`
        : `/store/vendor/products/${productId}/outofstock`

    await sdk.client.fetch(endpoint, {
      method: "POST",
      headers,
      body: { value },
    })

    return { success: true }
  } catch (error: any) {
    console.error("Error updating product metadata:", error)
    return {
      success: false,
      error: error.message || "Failed to update product metadata",
    }
  }
}

export const updateVariantMetadata = async (
  variantId: string,
  key: "OutOfStock" | "NotVisible",
  value: boolean
): Promise<{ success: boolean; error?: string }> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      return { success: false, error: "Not authenticated" }
    }

    const endpoint =
      key === "NotVisible"
        ? `/store/vendor/variants/${variantId}/nonvisible`
        : `/store/vendor/variants/${variantId}/outofstock`

    await sdk.client.fetch(endpoint, {
      method: "POST",
      headers,
      body: { value },
    })

    return { success: true }
  } catch (error: any) {
    console.error("Error updating variant metadata:", error)
    return {
      success: false,
      error: error.message || "Failed to update variant metadata",
    }
  }
}
