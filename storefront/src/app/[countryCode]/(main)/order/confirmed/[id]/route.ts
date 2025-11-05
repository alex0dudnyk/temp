import { getBaseURL } from "@/lib/util/env"
import { NextResponse } from "next/server"

export async function POST(
  request: Request,
  context: { params: { countryCode: string; id: string } }
) {
  const { countryCode, id } = await context.params

  const target = new URL(`/${countryCode}/order/confirmed/${id}`, getBaseURL())
  return NextResponse.redirect(target, 303)
}
