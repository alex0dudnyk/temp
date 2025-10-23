export function removeCoinsAmountInTitle(str: string | null | undefined) {
  return str ? str.replace(/\d+[Kk]?\s*(?=Coins)/, "").trim() : ""
}
