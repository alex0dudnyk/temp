export type PaytabsCredentials = {
  profileId: string
  serverKey: string
  clientKey: string
  region: string
  mode: "sandbox" | "production"
  returnUrl: string
  domain: string
  defaultSignatureKey?: string
}

export const paytabsCredentials: PaytabsCredentials = {
  profileId: "167724",
  serverKey: "SRJ9D2H2RH-JLTBKJMWRL-TWDMKJDHZB",
  clientKey: "CVK2BB-VD6G6B-72K6NV-TRV96Q",
  region: "GLOBAL",
  mode: "sandbox",
  returnUrl: "https://fresh-plants-scream.loca.lt/at/checkout",
  domain: "https://honest-bars-train.loca.lt",
  defaultSignatureKey: "",
}
