import { NextRequest, NextResponse } from "next/server"

/**
 * Handle PayTabs POST callback.
 * Reads respStatus from form data and redirects accordingly.
 * - "A" (Authorized) → redirect to checkout with status=success
 * - any other → redirect back to checkout without status
 */
export async function POST(
  request: NextRequest,
  { params }: { params: { countryCode: string } }
) {
  // PayTabs typically posts application/x-www-form-urlencoded which is readable via formData()
  const form = await request.formData()
  const respStatus = String(form.get("respStatus") ?? "")

  // Build absolute redirect URL preserving the countryCode segment
  const origin = new URL(request.url).origin
  const basePath = `/${params.countryCode}/checkout`
  const target = respStatus === "A" ? `${basePath}?status=success` : basePath

  return NextResponse.redirect(new URL(target, origin))
}
