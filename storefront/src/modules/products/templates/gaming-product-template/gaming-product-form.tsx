"use client"

import { FC, useMemo } from "react"
import { Form } from "@/lib/form"
import GamingProductInfo from "@/modules/products/templates/gaming-product-template/gaming-product-info"
import GamingProductActions from "@/modules/products/templates/gaming-product-template/gaming-product-actions"
import { toast } from "@medusajs/ui"
import { addToCartEventBus } from "@/lib/data/cart-event-bus"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import { getCurrentCoinsPrice, getVariantPrice } from "@/lib/util"
import {
  GamingProductInfo_FormSchema,
  gamingProductInfo_Schema,
} from "@/lib/schemas"
import { HttpTypes } from "@medusajs/types"
import { useSearchParams } from "next/navigation"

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

  const schema = gamingProductInfo_Schema({
    minQuantity: requiredQuantity,
    maxPacks: variant.inventory_quantity || 0,
    priceForMinQuantity: variantPrice?.calculated_price_number || 0,
  })

  const methods = useForm<GamingProductInfo_FormSchema>({
    resolver: zodResolver(schema),
    mode: "onChange",
    reValidateMode: "onChange",
    defaultValues: {
      price: getCurrentCoinsPrice({
        selectedQuantity: quantityFromUrl || 1,
        variantPrice: variantPrice?.calculated_price_number,
      }),
      coins: quantityFromUrl || 1,
      packs: quantityFromUrl || 1,
    },
  })

  const handleSubmitForm = async (data: GamingProductInfo_FormSchema) => {
    if (!variant?.id) {
      toast("Product variant not available")
      return
    }
    try {

      toast.loading("Adding to cart...", {duration: 1000})
      //Add to cart with the selected quantity
      addToCartEventBus.emitCartAdd({
        lineItems: [
          {
            productVariant: {
              ...variant,
              product,
            },
            quantity: data.coins,
          },
        ],
        regionId: region.id,
      })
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
