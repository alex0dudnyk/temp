"use server"

import { sdk } from "@/lib/config"
import { getAuthHeaders, getCacheOptions } from "@/lib/data/cookies"

export interface SocialLinks {
  sales_channel_id: string
  discord: string | null
  telegram: string | null
  tiktok: string | null
  youtube: string | null
  twitch: string | null
  instagram: string | null
}

export const getSocialLinks = async (): Promise<SocialLinks | null> => {
  const headers = {
    ...(await getAuthHeaders()),
  }

  const next = {
    ...(await getCacheOptions("social-links")),
    revalidate: 180,
  }
  // TODO: we should use the cache tag to invalidate the cache when the social links are updated
  try {
    const response = await sdk.client.fetch<{ social_links: SocialLinks }>(
      `/store/social-links`,
      {
        credentials: "include",
        method: "GET",
        headers,
        next,
        cache: "force-cache",
      }
    )

    return response.social_links
  } catch (error) {
    console.error("Failed to fetch social links:", error)
    return null
  }
}
