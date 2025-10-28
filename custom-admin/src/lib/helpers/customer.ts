"use server"

// import { sdk } from "@/lib/config"
// import medusaError from "@/lib/util/medusa-error"
// import { B2BCustomer } from "@/types/global"
// import { HttpTypes } from "@medusajs/types"
// import { track } from "@vercel/analytics/server"
// import { revalidateTag } from "next/cache"
// import { redirect } from "next/navigation"
// import { retrieveCart, updateCart } from "./cart"
// import { createCompany, createEmployee } from "./companies"
import { HttpTypes } from "@medusajs/types"
import {
    getAuthHeaders,
    getCacheOptions,
    getCacheTag,
    getCartId,
    removeAuthToken,
    removeCartId,
    setAuthToken,
} from "./cookies"

import {sdk} from "@lib/sdk";
import {revalidateTag} from "next/cache";
import medusaError from "./medusa-error";


export async function login(formData: { email: string, password: string }) {

    try {
        const loginResponse = await sdk.auth.login("customer", "emailpass", formData)
        console.log("loginResponse", loginResponse);
        //track("customer_logged_in")
        await setAuthToken(loginResponse as string)

        const [customerCacheTag] =
            await Promise.all([
                getCacheTag("customers"),
            ])

        revalidateTag(customerCacheTag)

        const customer = await retrieveCustomer()

        // await sdk.auth
        //     .login("customer", "emailpass", formData)
        //     .then(async (token) => {
        //
        //         setAuthToken(token as string)
        //
        //       // const [customerCacheTag, productsCacheTag, cartsCacheTag] =
        //       //     await Promise.all([
        //       //       getCacheTag("customers"),
        //       //       getCacheTag("products"),
        //       //       getCacheTag("carts"),
        //       //     ])
        //
        //      // revalidateTag(customerCacheTag)
        //
        //       // const customer = await retrieveCustomer()
        //       // const cart = await retrieveCart()
        //
        //       // if (customer?.employee?.company_id) {
        //       //   await updateCart({
        //       //     metadata: {
        //       //       ...cart?.metadata,
        //       //       company_id: customer.employee.company_id,
        //       //     },
        //       //   })
        //       // }
        //
        //       // revalidateTag(productsCacheTag)
        //       // revalidateTag(cartsCacheTag)
        //     })
    } catch (error: any) {
        console.error("custom admin login error", error)
        return error.toString()
    }

    // try {
    //  // await transferCart()
    // } catch (error: any) {
    //   return error.toString()
    // }
}

// type B2BCustomer
export const retrieveCustomer = async (): Promise<any | null> => {
  const authHeaders = await getAuthHeaders()

  if (!authHeaders) return null

  const headers = {
    ...authHeaders,
  }

  const next = {
    ...(await getCacheOptions("customers")),
  }

  return await sdk.client
    .fetch<{ customer: any }>(`/store/customers/me`, {
      method: "GET",
      query: {
        fields: "*orders",
      },
      headers,
      next,
      cache: "force-cache",
    })
    .then(({ customer }) => customer as any)
    .catch(() => null)
}

export const updateCustomer = async (body:  HttpTypes.StoreUpdateCustomer) => {
  const headers = {
    ...(await getAuthHeaders()),
  }

  const updateRes = await sdk.store.customer
    .update(body, {}, headers)
    .then(({ customer }) => customer)
    .catch(medusaError)

  const cacheTag = await getCacheTag("customers")
  revalidateTag(cacheTag)

  return updateRes
}
//
// export async function signup(_currentState: unknown, formData: FormData) {
//   const password = formData.get("password") as string
//   const customerType = formData.get("customer_type") as string
//   const isB2B = customerType === "B2B"
//
//   const customerForm = {
//     email: formData.get("email") as string,
//     first_name: formData.get("first_name") as string,
//     last_name: formData.get("last_name") as string,
//     phone: formData.get("phone") as string,
//     company_name: isB2B ? (formData.get("company_name") as string) : "",
//   }
//
//   try {
//     const token = await sdk.auth.register("customer", "emailpass", {
//       email: customerForm.email,
//       password: password,
//     })
//
//     const customHeaders = { authorization: `Bearer ${token}` }
//
//     const { customer: createdCustomer } = await sdk.store.customer.create(
//       customerForm,
//       {},
//       customHeaders
//     )
//
//     const loginToken = await sdk.auth.login("customer", "emailpass", {
//       email: customerForm.email,
//       password,
//     })
//
//     setAuthToken(loginToken as string)
//
//     let createdCompany = null
//     let createdEmployee = null
//
//     if (isB2B) {
//       const companyForm = {
//         name: formData.get("company_name") as string,
//         email: formData.get("email") as string,
//         phone: formData.get("company_phone") as string,
//         address: formData.get("company_address") as string,
//         city: formData.get("company_city") as string,
//         state: formData.get("company_state") as string,
//         zip: formData.get("company_zip") as string,
//         country: formData.get("company_country") as string,
//         currency_code: formData.get("currency_code") as string,
//       }
//
//       createdCompany = await createCompany(companyForm)
//
//       createdEmployee = await createEmployee({
//         company_id: createdCompany?.id as string,
//         customer_id: createdCustomer.id,
//         is_admin: true,
//         spending_limit: 0,
//       }).catch((err) => {
//         console.log("error creating employee", err)
//       })
//     }
//
//     const cacheTag = await getCacheTag("customers")
//     revalidateTag(cacheTag)
//
//     await transferCart()
//
//     return "success"
//   } catch (error: any) {
//     console.log("error", error)
//     return error.toString()
//   }
// }


// export async function signout(countryCode: string, customerId: string) {
//   await sdk.auth.logout()
//   removeAuthToken()
//   track("customer_logged_out")
//
//   // remove next line if want the cart to persist after logout
//   await removeCartId()
//
//   const [authCacheTag, customerCacheTag, productsCacheTag, cartsCacheTag] =
//     await Promise.all([
//       getCacheTag("auth"),
//       getCacheTag("customers"),
//       getCacheTag("products"),
//       getCacheTag("carts"),
//     ])
//
//   revalidateTag(authCacheTag)
//   revalidateTag(customerCacheTag)
//   revalidateTag(productsCacheTag)
//   revalidateTag(cartsCacheTag)
//
//   redirect(`/${countryCode}/account`)
// }
//
// export async function transferCart() {
//   const cartId = await getCartId()
//
//   if (!cartId) {
//     return
//   }
//
//   const headers = {
//     ...(await getAuthHeaders()),
//   }
//
//   await sdk.store.cart.transferCart(cartId, {}, headers)
//
//   const cartCacheTag = await getCacheTag("carts")
//
//   revalidateTag(cartCacheTag)
// }
//
// export const addCustomerAddress = async (
//   _currentState: unknown,
//   formData: FormData
// ): Promise<any> => {
//   const address = {
//     first_name: formData.get("first_name") as string,
//     last_name: formData.get("last_name") as string,
//     company: formData.get("company") as string,
//     address_1: formData.get("address_1") as string,
//     address_2: formData.get("address_2") as string,
//     city: formData.get("city") as string,
//     postal_code: formData.get("postal_code") as string,
//     province: formData.get("province") as string,
//     country_code: formData.get("country_code") as string,
//     phone: formData.get("phone") as string,
//   }
//
//   const headers = {
//     ...(await getAuthHeaders()),
//   }
//
//   return sdk.store.customer
//     .createAddress(address, {}, headers)
//     .then(async () => {
//       const cacheTag = await getCacheTag("customers")
//       revalidateTag(cacheTag)
//       return { success: true, error: null }
//     })
//     .catch((err) => {
//       return { success: false, error: err.toString() }
//     })
// }
//
// export const deleteCustomerAddress = async (
//   addressId: string
// ): Promise<void> => {
//   const headers = {
//     ...(await getAuthHeaders()),
//   }
//
//   await sdk.store.customer
//     .deleteAddress(addressId, headers)
//     .then(async () => {
//       const cacheTag = await getCacheTag("customers")
//       revalidateTag(cacheTag)
//       return { success: true, error: null }
//     })
//     .catch((err) => {
//       return { success: false, error: err.toString() }
//     })
// }
//
// export const updateCustomerAddress = async (
//   currentState: Record<string, unknown>,
//   formData: FormData
// ): Promise<any> => {
//   const addressId = currentState.addressId as string
//
//   const address = {
//     first_name: formData.get("first_name") as string,
//     last_name: formData.get("last_name") as string,
//     company: formData.get("company") as string,
//     address_1: formData.get("address_1") as string,
//     address_2: formData.get("address_2") as string,
//     city: formData.get("city") as string,
//     postal_code: formData.get("postal_code") as string,
//     province: formData.get("province") as string,
//     country_code: formData.get("country_code") as string,
//     phone: formData.get("phone") as string,
//   }
//
//   const headers = {
//     ...(await getAuthHeaders()),
//   }
//
//   return sdk.store.customer
//     .updateAddress(addressId, address, {}, headers)
//     .then(async () => {
//       const cacheTag = await getCacheTag("customers")
//       revalidateTag(cacheTag)
//       return { success: true, error: null }
//     })
//     .catch((err) => {
//       return { success: false, error: err.toString() }
//     })
// }
