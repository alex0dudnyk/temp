import { NextRequest } from "next/server"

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

  const basePath = `/${countryCode}/checkout`
  const target = respStatus === "A" ? `${basePath}?status=success` : basePath
  const absolute = new URL(target, "https://dev-gc.slife.guru/").toString()

  // Відповідаємо HTML, щоб виконати клієнтський перехід (GET) із куками
  const html = `<!doctype html>
<html><head>
  <meta http-equiv="refresh" content="0; url=${absolute}">
  <meta charset="utf-8" />
  <title>Redirecting…</title>
  <meta name="robots" content="noindex" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <script>window.top.location.replace(${JSON.stringify(absolute)})</script>
  <noscript><meta http-equiv="refresh" content="0; url=${absolute}" /></noscript>
  <link rel="canonical" href="${absolute}" />
  <meta http-equiv="refresh" content="0;url=${absolute}" />
  <meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate" />
  <meta http-equiv="Pragma" content="no-cache" />
  <meta http-equiv="Expires" content="0" />
  <style>body{font-family:system-ui,-apple-system,Segoe UI,Roboto,Ubuntu,Cantarell,Noto Sans,sans-serif;padding:2rem;text-align:center}</style>
  </head><body>
    <p>Redirecting to checkout… If you are not redirected, <a href="${absolute}">click here</a>.</p>
  </body></html>`

  return new Response(html, {
    status: 200,
    headers: { "Content-Type": "text/html; charset=utf-8" },
  })
}
