import { placeOrder } from "@/lib/data/cart"
import { getBaseURL } from "@/lib/util/env"
import { NextResponse } from "next/server"

function createRedirectHTML(url: string): string {
  return `<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Redirecting...</title>
  <meta http-equiv="refresh" content="0;url=${url}">
  <script>
    window.location.href = ${JSON.stringify(url)};
  </script>
</head>
<body>
  <p>Redirecting to <a href="${url}">${url}</a>...</p>
</body>
</html>`
}

export async function POST(
  request: Request,
  { params }: { params: { cart_id: string } }
) {
  const formData = await request.formData()

  const { respStatus, signature } = Object.fromEntries(formData)
  const { cart_id } = await params
  if (respStatus === "A") {
    try {
      const response = await placeOrder(cart_id, true)
      if (response.type === "cart") {
        const redirectUrl = new URL(
          `/payment/retry?cart_id=${cart_id}`,
          getBaseURL()
        )
        return new NextResponse(createRedirectHTML(redirectUrl.toString()), {
          status: 200,
          headers: {
            "Content-Type": "text/html",
          },
        })
      }
      const redirectUrl = new URL(
        `/order/confirmed/${response.order.id}`,
        getBaseURL()
      )
      return new NextResponse(createRedirectHTML(redirectUrl.toString()), {
        status: 200,
        headers: {
          "Content-Type": "text/html",
        },
      })
    } catch (error) {
      console.error(error)

      const redirectUrl = new URL(
        `/payment/retry?cart_id=${cart_id}`,
        getBaseURL()
      )
      return new NextResponse(createRedirectHTML(redirectUrl.toString()), {
        status: 200,
        headers: {
          "Content-Type": "text/html",
        },
      })
    }
  } else {
    const redirectUrl = new URL(
      `/payment/retry?cart_id=${cart_id}`,
      getBaseURL()
    )
    return new NextResponse(createRedirectHTML(redirectUrl.toString()), {
      status: 200,
      headers: {
        "Content-Type": "text/html",
      },
    })
  }
}
