export type PaytabsCredentials = {
  profileId: string
  serverKey: string
  clientKey: string
  region: string
  mode: "sandbox" | "production"
  returnUrl?: string
  domain: string
  defaultSignatureKey?: string
}

export const paytabsCredentials: PaytabsCredentials = {
  profileId: "167724",
  serverKey: "SRJ9D2H2RH-JLTBKJMWRL-TWDMKJDHZB",
  clientKey: "CVK2BB-VD6G6B-72K6NV-TRV96Q",
  region: "GLOBAL",
  mode: "sandbox",
  returnUrl: "https://dev-gc.slife.guru/checkout/return",
  domain: "dev-gc.slife.guru/",
  defaultSignatureKey: "4d34c2445c743cb73fd02a83638f0fcdcb33cc145ef9f5f03b5b4a2cb5511150",
}
