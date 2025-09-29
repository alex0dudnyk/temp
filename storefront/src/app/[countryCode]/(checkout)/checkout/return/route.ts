import { NextRequest, NextResponse } from "next/server"

/**
 * PayTabs return/callback endpoint.
 * Reads respStatus and redirects to the checkout page.
 */
export async function POST(
  request: NextRequest,
  { params }: { params: { countryCode: string } }
) {
  const form = await request.formData()
  const respStatus = String(form.get("respStatus") ?? "")

  const { countryCode } = await params

  const origin = new URL(request.url).origin
  const basePath = `/${countryCode}/checkout`
  const target = respStatus === "A" ? `${basePath}?status=success` : basePath

  return NextResponse.redirect(new URL(target, origin))
}
