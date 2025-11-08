"use server"

import { sdk } from "@/lib/config"
import { StoreCustomer } from "@medusajs/types"
import { revalidatePath } from "next/cache"
import { redirect } from "next/navigation"
import {
    getAllHeaders,
    removeAuthToken,
    removePublishableKey,
    setAuthToken,
    setPublishableKey
} from "./cookies"

export const getCustomer = async (): Promise<StoreCustomer | null> => {
  try {
    const headers = await getAllHeaders()

    if (!headers.authorization) {
      return null
    }

    const response = await sdk.client.fetch("/store/customers/me", {
      method: "GET",
      headers,
      cache: "no-store",
    })

    return (response as any)?.customer || null
  } catch (error) {
    console.error("Error fetching customer:", error)
    return null
  }
}

export async function loginAction(
  _currentState: unknown,
  formData: FormData
): Promise<{ success: boolean; error?: string }> {
  const email = formData.get("email") as string
  const password = formData.get("password") as string

  try {
    const token = await sdk.auth.login("customer", "emailpass", {
      email,
      password,
    })

    console.log("token", token);
    console.log("--------------------------------");

    // Отримати publishable key для конкретного vendor'а
    const headers = { authorization: `Bearer ${token}` }

    let resp: any
    let fetchError = false

    try {
      resp = await sdk.client.fetch("/customer/publishable-key", {
        method: "GET",
        headers,
      })
    } catch (error) {
      console.error("Failed to fetch publishable key:", error)
      fetchError = true
    }

    await setAuthToken(token as string)

    // Перевірка на помилку або відсутність publishable key
    if (fetchError || !resp || !resp.publishable_key) {
      await sdk.auth.logout()
      await removeAuthToken()
      await removePublishableKey()

      return {
        success: false,
        error: "Invalid credentials or no sales channel assigned.",
      }
    }

    const publishableKey = resp.publishable_key

    await setPublishableKey(publishableKey)

    console.log("✅ Login successful with publishable key:", publishableKey)

    revalidatePath("/")

    return { success: true }
  } catch (error: any) {
    console.error("Login error:", error)
    return { success: false, error: error.message || "Login failed" }
  }
}

export async function logoutAction() {
  try {
    await sdk.auth.logout()
  } catch (error) {
    console.error("Logout error:", error)
  }

  await removeAuthToken()
  await removePublishableKey()
  revalidatePath("/")
  redirect("/login")
}
