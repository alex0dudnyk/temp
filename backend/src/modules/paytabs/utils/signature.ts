import { createHmac, timingSafeEqual } from "crypto"

function getHeader(headers: Record<string, any>, name: string): string | undefined {
  const lc = name.toLowerCase()
  for (const key of Object.keys(headers || {})) {
    if (key.toLowerCase() === lc) {
      const val = (headers as any)[key]
      return Array.isArray(val) ? val[0] : val
    }
  }
  return undefined
}

export function verifyPaytabsSignature(
  headers: Record<string, any>,
  rawBody: string | Buffer,
  keys: Array<string | undefined>
): boolean {
  const signature = getHeader(headers, "signature")
  if (!signature) {
    return false
  }

  const payloadBuffer = Buffer.isBuffer(rawBody)
    ? rawBody
    : Buffer.from(typeof rawBody === "string" ? rawBody : JSON.stringify(rawBody))

  for (const key of keys) {
    if (!key) continue
    const hmac = createHmac("sha256", key)
    hmac.update(payloadBuffer)
    const digestHex = hmac.digest("hex")

    try {
      const a = Buffer.from(digestHex, "hex")
      const b = Buffer.from(signature, "hex")
      if (a.length === b.length && timingSafeEqual(a, b)) {
        return true
      }
    } catch {
      // ignore malformed signature
    }
  }

  return false
}
