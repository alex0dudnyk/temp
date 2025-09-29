import { getPaytabsBaseUrl } from "./endpoints"

export async function paytabsVerify(
  region: string,
  mode: "sandbox" | "production",
  serverKey: string,
  profileId: string,
  tranRef: string
): Promise<any> {
  const baseUrl = getPaytabsBaseUrl(region, mode)
  const url = `${baseUrl}/payment/query`

  const resp = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      authorization: serverKey,
    },
    body: JSON.stringify({
      profile_id: profileId,
      tran_ref: tranRef,
    }),
  })

  if (!resp.ok) {
    throw new Error(`PayTabs verify failed: ${resp.status}`)
  }

  return resp.json()
}
