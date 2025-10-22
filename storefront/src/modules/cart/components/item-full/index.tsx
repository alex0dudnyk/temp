"use client"

import { useCart } from "@/lib/context/cart-context"
import PromotionCode from "@/modules/checkout/components/promotion-code"
import LineItemPrice from "@/modules/common/components/line-item-price"
import { B2BCart } from "@/types"
import { Trash } from "@medusajs/icons"
import { HttpTypes } from "@medusajs/types"
import { Container, Divider, clx } from "@medusajs/ui"
import Image from "next/image"
import { startTransition, useEffect, useRef, useState } from "react"

type ItemProps = {
  cart: B2BCart
  item: HttpTypes.StoreCartLineItem
  showBorders?: boolean
  currencyCode: string
  disabled?: boolean
}

const formatQuantity = (quantity: number) => {
  if (+quantity >= 1000) {
    return `${(+quantity / 1000).toFixed(0)}K`
  }
  return quantity
}

const ItemFull = ({
  cart,
  item,
  showBorders = true,
  currencyCode,
  disabled,
}: ItemProps) => {
  const [updating, setUpdating] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const [quantity, setQuantity] = useState(item.quantity.toString())

  const { handleDeleteItem, handleUpdateCartQuantity } = useCart()

  const updateTimeoutRef = useRef<ReturnType<typeof setTimeout> | null>(null)
  const pendingQuantityRef = useRef<number | null>(null)

  const scheduleQuantityUpdate = (finalQuantity: number) => {
    if (updateTimeoutRef.current) {
      clearTimeout(updateTimeoutRef.current)
      updateTimeoutRef.current = null
    }

    pendingQuantityRef.current = finalQuantity

    updateTimeoutRef.current = setTimeout(async () => {
      const quantityToApply = pendingQuantityRef.current ?? finalQuantity
      console.log("[Cart.ItemFull] debounced update fired", {
        lineItemId: item.id,
        quantityToApply,
      })
      await handleUpdateCartQuantity(item.id, quantityToApply)
      console.log("[Cart.ItemFull] debounced update finished", {
        lineItemId: item.id,
        quantityToApply,
      })
      updateTimeoutRef.current = null
      pendingQuantityRef.current = null
    }, 300)
  }

  const flushQuantityUpdate = async (overrideQuantity?: number) => {
    if (updateTimeoutRef.current) {
      clearTimeout(updateTimeoutRef.current)
      updateTimeoutRef.current = null
    }

    const finalQuantity =
      overrideQuantity ?? pendingQuantityRef.current ?? Number(quantity)

    console.log("[Cart.ItemFull] flush update", {
      lineItemId: item.id,
      finalQuantity,
    })

    pendingQuantityRef.current = null
    await handleUpdateCartQuantity(item.id, finalQuantity)
    console.log("[Cart.ItemFull] flush update finished", {
      lineItemId: item.id,
      finalQuantity,
    })
  }

  const changeQuantity = async (newQuantity: number) => {
    setError(null)
    // setUpdating(true)

    startTransition(() => {
      setQuantity(newQuantity.toString())
    })
    scheduleQuantityUpdate(Number(newQuantity))
  }

  useEffect(() => {
    setQuantity(item.quantity.toString())
  }, [item.quantity])

  const handleBlur = (value: number) => {
    if (value === item.quantity) {
      return
    }

    if (value > maxQuantity) {
      flushQuantityUpdate(maxQuantity)
      return
    }

    if (value < 1) {
      setUpdating(true)
      handleDeleteItem(item.id)
      setUpdating(false)
      return
    }
    flushQuantityUpdate(value)
  }

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (disabled) {
      return
    }

    if (e.key === "Enter") {
      flushQuantityUpdate(Number(quantity))
    }

    if (e.key === "ArrowUp" && e.shiftKey) {
      e.preventDefault()
      setQuantity((Number(quantity) + 10).toString())
    }

    if (e.key === "ArrowDown" && e.shiftKey) {
      e.preventDefault()
      setQuantity((Number(quantity) - 10).toString())
    }
  }

  const maxQuantity = item.variant?.inventory_quantity ?? 100
  const coinsPerPack =
    (item.variant?.metadata?.required_quantity as number) ?? 1
  const coins = +quantity * coinsPerPack

  const handleDelete = async (id: string) => {
    await handleDeleteItem(id)
  }

  return (
    <Container
      className={clx(
        "flex gap-[20px] w-full h-full items-center justify-between p-[30px] bg-[#F1FAF7] rounded-[20px]",
        {
          "shadow-none": !showBorders,
        }
      )}
    >
      <div className={"flex flex-col gap-y-[10px] w-full"}>
        {/*......... cart title block ..........*/}
        <h6 className={"font-normal text-[14px] leading-[100%] tracking-[0%]"}>
          {item.product?.title}
        </h6>

        <div className="flex gap-x-[20px] justify-between">
          {/*......... cart icon block ..........*/}
          <div className="max-w-[80px] max-h-[80px] w-full h-full bg-green-100 rounded-[20px]">
            <Image
              src={"/coin.png"}
              loading={"lazy"}
              alt={"product icon"}
              width={80}
              height={80}
              className={"rounded-[20px]"}
            />
          </div>

          {/*......... cart info block ..........*/}
          <div className="flex flex-col flex-1">
            <p className="font-normal text-[14px] text-[rgba(0, 0, 0, 0.5)]">
              Coins
            </p>

            <p className="text-[#05295E] font-bold text-[16px]">
              {item.variant?.title}
              <span className="ml-[10px] font-[Manrope] font-normal text-[14px] capitalize">
                {" "}
                PS4 / PS5 | Comfort Trade | Estimated Delivery Time: 2-4 hours
              </span>
            </p>
            {/*......... actions ..........*/}
            <div className="flex gap-x-[10px] align-center">
              <button
                onClick={() => changeQuantity(item.quantity - 1)}
                disabled={item.quantity <= 1 || disabled}
                className="text-[2rem] !bg-transparent !text-[#05295E]"
              >
                –
              </button>
              <div className="px-[12px] py-[6px] bg-green-100 border border-green-200 rounded-2xl text-blue-900 font-normal text-[14px] leading-[100%] tracking-[0%] flex items-center">
                {formatQuantity(coins)}
              </div>
              <button
                onClick={() => changeQuantity(item.quantity + 1)}
                disabled={item.quantity >= maxQuantity || disabled}
                className="text-[2rem] !bg-transparent flex items-center justify-center !text-[#05295E]  hover:bg-gray-600/50"
              >
                +
              </button>
            </div>
          </div>
          {/*......... cart price block ..........*/}
          <div className="flex flex-col items-start justify-between min-h-full self-stretch">
            <LineItemPrice
              className="hidden small:flex"
              item={item}
              currencyCode={currencyCode}
              style="default"
            />

            <button
              onClick={() => handleDelete(item.id)}
              className={
                "flex self-end items-center justify-center h-[30px] w-[30px] !bg-transparent text-[#05295E]"
              }
            >
              <Trash className={"text-[#05295E] scale-[1.5]"} />
            </button>
          </div>
        </div>
        <Divider className={"p-x-[20px]"} />

        {/*......... accordion promotion code block ..........*/}
        <PromotionCode cart={cart} />
      </div>

      {/*<div className="flex gap-x-4 items-start">
        <div className="flex flex-col gap-y-2 justify-between min-h-full self-stretch">
          <div className="flex flex-col">
            <span className="text-gray-400 text-[0.6rem]">BRAND</span>

            <span className="txt-medium-plus text-white">
              {item.product?.title}
            </span>
            <span className="text-gray-400 text-xs">{item.variant?.title}</span>
          </div>
          <div className="flex small:flex-row flex-col gap-2">
            <LineItemPrice
              className="flex small:hidden self-start"
              item={item}
              currencyCode={currencyCode}
            />
            <div className="flex gap-x-2">
              <div className="flex gap-x-3 shadow-[0_0_0_1px_rgba(0,0,0,0.1)] rounded-full w-fit p-px items-center">
                <button
                  className={clx(
                    "w-4 h-4 flex items-center justify-center text-gray-400 hover:bg-gray-600/50 rounded-full text-md",
                    disabled ? "opacity-50 pointer-events-none" : "opacity-100"
                  )}
                  onClick={() => changeQuantity(item.quantity - 1)}
                  disabled={item.quantity <= 1 || disabled}
                >
                  -
                </button>
                <span className="w-4 h-4 flex items-center justify-center text-white text-xs">
                  {updating ? (
                    <Spinner size="12" />
                  ) : (
                    <Input
                      className={clx(
                        "w-10 h-4 flex items-center justify-center text-center text-white text-xs [appearance:textfield] [&::-webkit-outer-spin-button]:appearance-none [&::-webkit-inner-spin-button]:appearance-none bg-transparent shadow-none",
                        disabled
                          ? "opacity-50 pointer-events-none"
                          : "opacity-100"
                      )}
                      type="number"
                      value={quantity}
                      onChange={(e) => {
                        setQuantity(e.target.value)
                      }}
                      onBlur={(e) => {
                        handleBlur(Number(e.target.value))
                      }}
                      onKeyDown={(e) => handleKeyDown(e)}
                      disabled={disabled}
                    />
                  )}
                </span>
                <button
                  className={clx(
                    "w-4 h-4 flex items-center justify-center text-gray-400 hover:bg-gray-600/50 rounded-full text-md",
                    disabled ? "opacity-50 pointer-events-none" : "opacity-100"
                  )}
                  onClick={() => changeQuantity(item.quantity + 1)}
                  disabled={item.quantity >= maxQuantity || disabled}
                >
                  +
                </button>
              </div>

              <DeleteButton id={item.id} disabled={disabled} />
            </div>
            <AddNoteButton
              item={item as HttpTypes.StoreCartLineItem}
              disabled={disabled}
            />
          </div>
        </div>
      </div>*/}

      {/*<div className="flex flex-col items-start justify-between min-h-full self-stretch">
        <LineItemPrice
          className="hidden small:flex"
          item={item}
          currencyCode={currencyCode}
          style="default"
        />
      </div>*/}
    </Container>
  )
}

export default ItemFull
