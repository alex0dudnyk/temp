import { sdk } from "@/lib/config"
import { getAuthHeaders } from "@/lib/data/cookies"
import { getProductByHandle } from "@/lib/data/products"
import { getRegion, listRegions } from "@/lib/data/regions"
import {
  getNonVisibleProductIdsByIds,
  getNonVisibleVariantIdsByIds,
  getOutOfStockProductIdsByIds,
  getOutOfStockVariantIdsByIds,
} from "@/lib/data/vendor"
import GamingProductTemplate from "@/modules/products/templates/gaming-product-template"
import { Metadata } from "next"
import { notFound } from "next/navigation"
import { Suspense } from "react"
import { retrieveCart } from "@/lib/data/cart"
import { CartProvider } from "@/lib/context/cart-context"

export const dynamic = "force-dynamic"
export const revalidate = 0

export const dynamicParams = true

type Props = {
  params: { countryCode: string; handle: string; variantId: string }
}

export async function generateStaticParams() {
  try {
    const countryCodes = await listRegions().then((regions) =>
      regions?.map((r) => r.countries?.map((c) => c.iso_2)).flat()
    )

    if (!countryCodes) {
      return []
    }

    const { products } = await sdk.store.product.list(
      { fields: "handle" },
      { next: { tags: ["products"] }, ...(await getAuthHeaders()) }
    )

    return countryCodes
      .map((countryCode) =>
        products.map((product) => ({
          countryCode,
          handle: product.handle,
        }))
      )
      .flat()
      .filter((param) => param.handle)
  } catch (error) {
    console.error(
      `Failed to generate static paths for product pages: ${
        error instanceof Error ? error.message : "Unknown error"
      }.`
    )
    return []
  }
}

export async function generateMetadata(props: Props): Promise<Metadata> {
  const params = await props.params
  const { handle } = params
  const region = await getRegion(params.countryCode)

  if (!region) {
    notFound()
  }

  const product = await getProductByHandle(handle, region.id)

  if (!product) {
    notFound()
  }

  return {
    title: `${product.title} | Gaming coins`,
    description: `${product.title}`,
    openGraph: {
      title: `${product.title} | Gaming coins`,
      description: `${product.title}`,
      images: product.thumbnail ? [product.thumbnail] : [],
    },
  }
}

export default async function ProductPage(props: Props) {
  const params = await props.params
  const region = await getRegion(params.countryCode)

  if (!region) {
    notFound()
  }

  const pricedProduct = await getProductByHandle(params.handle, region.id)
  if (!pricedProduct) {
    notFound()
  }

  // Adjust stock/visibility at product and variant level (vendor flags)
  const productIds = [pricedProduct.id]
  const variantIds =
    pricedProduct.variants?.map((v) => v.id!).filter(Boolean) || []
  let adjustedProduct = pricedProduct
  try {
    const [nonVisibleProducts, oosProducts] = await Promise.all([
      getNonVisibleProductIdsByIds(productIds),
      getOutOfStockProductIdsByIds(productIds),
    ])

    const productIsNonVisible = nonVisibleProducts.includes(pricedProduct.id)
    const productIsOOS = oosProducts.includes(pricedProduct.id)

    if (productIsNonVisible || productIsOOS) {
      adjustedProduct = {
        ...pricedProduct,
        variants: (pricedProduct.variants || []).map((v) => ({
          ...v,
          inventory_quantity: 0,
        })),
      }
      console.log("--------------------------------")
      console.log("1")
      console.log("--------------------------------")
    } else if (variantIds.length) {
      const [nonVisibleVariantIds, oosVariantIds] = await Promise.all([
        getNonVisibleVariantIdsByIds(variantIds),
        getOutOfStockVariantIdsByIds(variantIds),
      ])

      adjustedProduct = {
        ...pricedProduct,
        variants: (pricedProduct.variants || []).map((v) =>
          nonVisibleVariantIds.includes(v.id!) || oosVariantIds.includes(v.id!)
            ? { ...v, inventory_quantity: 0 }
            : v
        ),
      }
      console.log("--------------------------------")
      console.log("2")
      console.log("--------------------------------")
    }
  } catch {
    adjustedProduct = pricedProduct
  }

  return (
    <Suspense fallback={null}>
      {/* Provide cart context for client components */}
      <CartProvider cart={await retrieveCart().catch(() => null)}>
        <GamingProductTemplate
          product={adjustedProduct}
          region={region}
          countryCode={params.countryCode}
          variantId={params.variantId}
        />
      </CartProvider>
    </Suspense>
  )
}
