"use server"

import { sdk } from "@/lib/config"
import { getAllHeaders } from "./cookies"

export interface SocialLinks {
  discord: string | null
  telegram: string | null
  tiktok: string | null
  youtube: string | null
  twitch: string | null
  instagram: string | null
}

export async function getSocialLinks(): Promise<SocialLinks | null> {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      return null
    }

    const response: any = await sdk.client.fetch("/store/vendor/social-links", {
      method: "GET",
      headers,
      cache: "no-store",
    })

    return response?.social_links || null
  } catch (error) {
    console.error("Error fetching social links:", error)
    return null
  }
}

export async function updateSocialLinks(
  socialLinks: SocialLinks
): Promise<{ success: boolean; error?: string }> {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      return {
        success: false,
        error: "Not authenticated",
      }
    }

    const dataToSend = Object.fromEntries(
      Object.entries(socialLinks).map(([key, value]) => [
        key,
        value === "" ? null : value,
      ])
    )

    await sdk.client.fetch("/store/vendor/social-links", {
      method: "PUT",
      headers,
      body: dataToSend,
    })

    return { success: true }
  } catch (error: any) {
    console.error("Error updating social links:", error)
    return {
      success: false,
      error: error.message || "Failed to update social links",
    }
  }
}
