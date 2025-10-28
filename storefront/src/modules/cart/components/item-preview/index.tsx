"use client"

import { removeCoinsAmountInTitle } from "@/lib/util/remove-coins-amount-in-title"
import LineItemPrice from "@/modules/common/components/line-item-price"
import PlaceholderImage from "@/modules/common/icons/placeholder-image"
import { HttpTypes } from "@medusajs/types"
import { clx, Container } from "@medusajs/ui"
import Image from "next/image"

type ItemProps = {
  item: HttpTypes.StoreCartLineItem
  showBorders?: boolean
  currencyCode: string
}

const ItemPreview = ({ item, showBorders = true, currencyCode }: ItemProps) => {
  const { handle } = item.variant?.product ?? {}

  const maxQuantity = item.variant?.inventory_quantity ?? 100

  const requiredQuantity =
    (item.variant?.metadata?.required_quantity as number) ?? 1

  function formatAmount(amount: number | null | undefined) {
    if (amount === null || amount === undefined) {
      return ""
    }

    return amount / 1000 + "K"
  }

  return (
    <Container
      className={clx(
        "flex gap-4 w-full h-full items-center justify-between p-0 theme-card",
        {
          "shadow-none": !showBorders,
        }
      )}
    >
      <div className="flex gap-x-4 items-start">
        {/*<LocalizedClientLink href={`/products/${handle}`}>*/}
        {/*  <Thumbnail*/}
        {/*    thumbnail={item.thumbnail}*/}
        {/*    size="square"*/}
        {/*    className="bg-neutral-100 rounded-lg w-10 h-10"*/}
        {/*  />*/}
        {/*</LocalizedClientLink>*/}

        <div className="max-w-[80px] max-h-[80px] w-full h-full bg-[#d9f6e8] rounded-[20px]">
          {item.thumbnail ? (
            <Image
              src={item.thumbnail}
              loading={"lazy"}
              alt={"cart item icon"}
              width={80}
              height={80}
              className={"rounded-[20px]"}
            />
          ) : (
            <PlaceholderImage size={80} />
          )}
        </div>

        <div className="flex flex-col gap-y-2 justify-between min-h-full self-stretch">
          <div className="flex flex-col">
            <span className="txt-medium-plus text-neutral-950">
              {item.product?.title}
            </span>
            <span className="text-neutral-600 text-xs">
              {removeCoinsAmountInTitle(item.variant?.title)}
            </span>
          </div>
          <div className="flex small:flex-row flex-col gap-2">
            {(item.metadata?.note as string) && (
              <div className="flex gap-x-1">
                <span className="text-neutral-950 text-xs">Note:</span>
                <span className="text-xs text-neutral-600 italic truncate max-w-44 pr-px">
                  {item.metadata?.note as string}
                </span>
              </div>
            )}
          </div>
        </div>
      </div>
      <div className="flex flex-col-reverse items-end justify-between">
        <LineItemPrice
          className="hidden small:flex"
          item={item}
          style="tight"
          currencyCode={currencyCode}
        />
        <span className="self-end text-xs text-neutral-600 italic">
          {formatAmount(item.quantity * (requiredQuantity ?? 1))}
        </span>
      </div>
    </Container>
  )
}

export default ItemPreview
