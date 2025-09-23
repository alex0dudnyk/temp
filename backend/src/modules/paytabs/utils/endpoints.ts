export function getPaytabsBaseUrl(region: string, mode: "sandbox" | "production"): string {
  const normalizedRegion = (region || "GLOBAL").toUpperCase()
  const isSandbox = mode === "sandbox"

  switch (normalizedRegion) {
    case "GLOBAL":
    default:
      return isSandbox
        ? "https://secure-global.paytabs.com"
        : "https://secure-global.paytabs.com"
  }
}
