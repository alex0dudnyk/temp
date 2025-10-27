"use server"

import { sdk } from "@/lib/config"
import { getAuthHeaders } from "@/lib/data/cookies"

type NonVisibleProductsResponse = {
  non_visible_product_ids: string[]
  count?: number
  offset?: number
  limit?: number
}

type OutOfStockProductsResponse = {
  oos_product_ids: string[]
  count?: number
  offset?: number
  limit?: number
}

type NonVisibleVariantsResponse = {
  non_visible_variant_ids: string[]
  count?: number
  offset?: number
  limit?: number
}

type OutOfStockVariantsResponse = {
  oos_variant_ids: string[]
  count?: number
  offset?: number
  limit?: number
}

export async function getNonVisibleProductIdsByIds(
  productIds: string[]
): Promise<string[]> {
  return fetchIdList<NonVisibleProductsResponse>({
    endpoint: "/store/vendor/products/nonvisible",
    queryKey: "product_id",
    responseKey: "non_visible_product_ids",
    ids: productIds,
  })
}

export async function getOutOfStockProductIdsByIds(
  productIds: string[]
): Promise<string[]> {
  return fetchIdList<OutOfStockProductsResponse>({
    endpoint: "/store/vendor/products/outofstock",
    queryKey: "product_id",
    responseKey: "oos_product_ids",
    ids: productIds,
  })
}

export async function getNonVisibleVariantIdsByIds(
  variantIds: string[]
): Promise<string[]> {
  return fetchIdList<NonVisibleVariantsResponse>({
    endpoint: "/store/vendor/variants/nonvisible",
    queryKey: "variant_id",
    responseKey: "non_visible_variant_ids",
    ids: variantIds,
  })
}

export async function getOutOfStockVariantIdsByIds(
  variantIds: string[]
): Promise<string[]> {
  return fetchIdList<OutOfStockVariantsResponse>({
    endpoint: "/store/vendor/variants/outofstock",
    queryKey: "variant_id",
    responseKey: "oos_variant_ids",
    ids: variantIds,
  })
}

type FetchIdListInput<TResponse> = {
  endpoint: string
  queryKey: string
  responseKey: keyof TResponse
  ids: string[]
}

async function fetchIdList<TResponse>({
  endpoint,
  queryKey,
  responseKey,
  ids,
}: FetchIdListInput<TResponse>): Promise<string[]> {
  if (!ids?.length) {
    return []
  }

  try {
    const headers = {
      ...(await getAuthHeaders()),
    }

    const response = await sdk.client.fetch<TResponse>(endpoint, {
      credentials: "include",
      method: "GET",
      query: {
        [queryKey]: ids as any,
      } as any,
      headers,
      cache: "no-store",
    })

    const value = (response as any)?.[responseKey as string]
    return Array.isArray(value) ? (value as string[]) : []
  } catch {
    return []
  }
}
