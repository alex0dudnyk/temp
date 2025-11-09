"use server"

import { cookies as nextCookies } from "next/headers"

export const getAuthHeaders = async (): Promise<
  { authorization: string } | {}
> => {
  try {
    const cookies = await nextCookies()
    const token = cookies.get("_medusa_jwt")?.value

    if (token) {
      return { authorization: `Bearer ${token}` }
    }

    return {}
  } catch (error) {
    return {}
  }
}

// Helper для отримання всіх необхідних headers (auth + publishable key)
export const getAllHeaders = async (): Promise<Record<string, string>> => {
  const authHeaders = await getAuthHeaders()
  const publishableKey = await getPublishableKey()

  return {
    ...authHeaders,
    ...(publishableKey ? { "x-publishable-api-key": publishableKey } : {}),
  } as Record<string, string>
}

export const setAuthToken = async (token: string) => {
  const cookies = await nextCookies()

  cookies.set("_medusa_jwt", token, {
    maxAge: 60 * 60 * 24 * 7, // 7 days
    httpOnly: true,
    sameSite: "strict",
    secure: process.env.NODE_ENV === "production",
  })
}

export const removeAuthToken = async () => {
  const cookies = await nextCookies()
  cookies.delete("_medusa_jwt")
}

export const getPublishableKey = async (): Promise<string | null> => {
  try {
    const cookies = await nextCookies()
    return cookies.get("_medusa_publishable_key")?.value || null
  } catch (error) {
    return null
  }
}

export const setPublishableKey = async (key: string) => {
  const cookies = await nextCookies()
  cookies.set("_medusa_publishable_key", key, {
    maxAge: 60 * 60 * 24 * 7, // 7 days
    httpOnly: false, // Має бути доступний з client-side
    sameSite: "strict",
    secure: process.env.NODE_ENV === "production",
  })
}

export const removePublishableKey = async () => {
  const cookies = await nextCookies()
  cookies.delete("_medusa_publishable_key")
}
