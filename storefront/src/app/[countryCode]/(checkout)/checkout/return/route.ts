import { getBaseURL } from "@/lib/util/env"
import { NextRequest, NextResponse } from "next/server"

/**
 * PayTabs return/callback endpoint.
 * Reads respStatus and redirects to the checkout page.
 */
export async function POST(
  request: NextRequest,
  { params }: { params: { countryCode: string } }
) {
  console.log("--------------------------------")
  console.log("request.url", request.url)
  console.log("getBaseURL", getBaseURL())
  console.log("--------------------------------")
  const form = await request.formData()
  const respStatus = String(form.get("respStatus") ?? "")

  const { countryCode } = await params

  const basePath = `/${countryCode}/checkout`
  const target = respStatus === "A" ? `${basePath}?status=success` : basePath
  // Будуємо абсолютну URL на базі поточного запиту, щоб уникнути некоректних BASE_URL
  const absolute = new URL(target, request.url)
  return NextResponse.redirect(absolute.toString())
}
