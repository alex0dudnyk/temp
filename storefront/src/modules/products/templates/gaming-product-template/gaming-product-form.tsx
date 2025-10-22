"use client"

import { addToCartEventBus } from "@/lib/data/cart-event-bus"
import { Form } from "@/lib/form"
import { GamingProductInfo_FormSchema } from "@/lib/schemas"
import { getCurrentCoinsPrice, getVariantPrice } from "@/lib/util"
import GamingProductActions from "@/modules/products/templates/gaming-product-template/gaming-product-actions"
import GamingProductInfo from "@/modules/products/templates/gaming-product-template/gaming-product-info"
import { HttpTypes } from "@medusajs/types"
import { toast } from "@medusajs/ui"
import { useSearchParams } from "next/navigation"
import { FC, useMemo } from "react"
import { useForm } from "react-hook-form"

interface IGamingProductForm_Props {
  product: HttpTypes.StoreProduct
  region: HttpTypes.StoreRegion
  variant?: HttpTypes.StoreProductVariant
  variantId: string
}

export const GamingProductForm: FC<IGamingProductForm_Props> = ({
  product,
  region,
  variant,
  variantId,
}) => {
  if (!variant) {
    return null
  }
  const searchParams = useSearchParams()
  const quantityFromUrl = Number(searchParams.get("quantity"))
  //const maxQuantityPacks = variant?.inventory_quantity || 0
  const variantPrice = useMemo(() => getVariantPrice(variant), [variant])
  //const packPrice = variantPrice?.calculated_price_number || 0
  const requiredQuantity = (variant.metadata?.required_quantity as number) || 1

  // Ensure at least 1 pack on init; floor any fractional quantity
  const initialPacks = Math.max(1, Math.floor(quantityFromUrl || 1))
  console.log("[GamingProductForm] init defaults", {
    quantityFromUrl,
    initialPacks,
    requiredQuantity,
    packPrice: variantPrice?.calculated_price_number || 0,
  })

  const methods = useForm({
    defaultValues: {
      price: getCurrentCoinsPrice({
        selectedQuantity: initialPacks,
        variantPrice: variantPrice?.calculated_price_number,
      }),
      coins: initialPacks * requiredQuantity,
      packs: initialPacks,
    },
  })

  const handleSubmitForm = async (data: GamingProductInfo_FormSchema) => {
    if (!variant?.id) {
      toast("Product variant not available")
      return
    }
    try {
      //Add to cart with the selected quantity
      addToCartEventBus.emitCartAdd({
        lineItems: [
          {
            productVariant: {
              ...variant,
              product,
            },
            quantity: data.packs,
          },
        ],
        regionId: region.id,
      })
      toast.success("Added to cart")
    } catch (error) {
      console.error("Error during purchase:", error)
      toast("Error occurred during purchase. Please try again.")
    }
  }

  return (
    <Form
      methods={methods}
      onSubmit={methods.handleSubmit(handleSubmitForm)}
      className="grid grid-rows-1 lg:grid-cols-[7fr_5fr] gap-5"
    >
      {/* Price and Quantity Card */}
      <div className="flex-1">
        <GamingProductInfo
          product={product}
          region={region}
          variantId={variantId}
        />
      </div>

      {/* Buy Card */}
      <div className="flex-1">
        <GamingProductActions
          product={product}
          region={region}
          variantId={variantId}
        />
      </div>
    </Form>
  )
}
