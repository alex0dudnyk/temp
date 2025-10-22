"use client"

import { useCart } from "@/lib/context/cart-context"
import { checkSpendingLimit } from "@/lib/util/check-spending-limit"
import { getCheckoutStep } from "@/lib/util/get-checkout-step"
import { convertToLocale } from "@/lib/util/money"
import AppliedPromotions from "@/modules/cart/components/applied-promotions"
import ApprovalStatusBanner from "@/modules/cart/components/approval-status-banner"
import ItemsTemplate from "@/modules/cart/templates/items"
import Button from "@/modules/common/components/button"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import ShoppingBag from "@/modules/common/icons/shopping-bag"
import FreeShippingPriceNudge from "@/modules/shipping/components/free-shipping-price-nudge"
import ActiveNavLink from "@/modules/layout/components/active-nav-link"
import { B2BCustomer } from "@/types"
import { StoreFreeShippingPrice } from "@/types/shipping-option/http"
import { ExclamationCircle, LockClosedSolidMini } from "@medusajs/icons"
import { Drawer, Text } from "@medusajs/ui"
import { usePathname } from "next/navigation"
import { useEffect, useMemo, useRef, useState } from "react"
import { useTranslation } from "@/hooks/use-translation"
import clsx from "clsx";

type CartDrawerProps = {
  customer: B2BCustomer | null
  freeShippingPrices: StoreFreeShippingPrice[]
}

const CartDrawer = ({
  customer,
  freeShippingPrices,
  ...props
}: CartDrawerProps) => {
  const [activeTimer, setActiveTimer] = useState<NodeJS.Timer | undefined>(
    undefined
  )
  const [isOpen, setIsOpen] = useState(false)
  const { t } = useTranslation()

  const open = () => setIsOpen(true)
  const close = () => setIsOpen(false)

  const { cart } = useCart()

  const items = cart?.items || []
  const promotions = cart?.promotions || []

  const totalItems = useMemo(
    () =>
      items?.reduce((acc, item) => {
        return acc + item.quantity
      }, 0) || 0,
    [items]
  )

  const subtotal = useMemo(() => cart?.item_subtotal ?? 0, [cart])

  const spendLimitExceeded = useMemo(
    () => checkSpendingLimit(cart, customer),
    [cart, customer]
  )

  const itemRef = useRef<number>(totalItems || 0)

  const timedOpen = () => {
    if (isOpen) {
      return
    }

    open()

    const timer = setTimeout(close, 500000)

    setActiveTimer(timer)
  }

  // Clean up the timer when the component unmounts
  useEffect(() => {
    return () => {
      if (activeTimer) {
        clearTimeout(activeTimer)
      }
    }
  }, [activeTimer])

  const pathname = usePathname()

  const cancelTimer = () => {
    if (activeTimer) {
      clearTimeout(activeTimer)
    }
  }

  // open cart dropdown when modifying the cart items, but only if we're not on the cart page
  useEffect(() => {
    if (
      //itemRef.current !== totalItems &&
      !pathname.includes("/cart") &&
      !pathname.includes("/account")
    ) {
      timedOpen()
      return
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [totalItems, itemRef.current])

  //close cart drawer when navigating to a different page
  useEffect(() => {
    cancelTimer()
    close()
  }, [pathname])

  const checkoutStep = cart ? getCheckoutStep(cart) : undefined
  const checkoutPath = customer
    ? checkoutStep
      ? `/checkout?step=${checkoutStep}`
      : "/checkout"
    : "/account"

  console.log("cart", cart)

  return (
    <>
      {isOpen && (
        <div className="fixed inset-[-2rem] z-10 backdrop-blur-sm p-0" />
      )}
      <Drawer
        onMouseEnter={cancelTimer}
        className="rounded-[20px] m-[35px] bg-none z-50"
        open={isOpen}
        onOpenChange={setIsOpen}
        {...(props as any)}
      >
        <Drawer.Trigger asChild>
          <ActiveNavLink href="/cart">
            <button
              className="cart-button flex gap-[10px] items-center text-xl"
              data-testid="cart-button"
            >
              <ShoppingBag />
              <span>
                {cart && items && items.length > 0
                  ? convertToLocale({
                      amount: subtotal,
                      currency_code: cart.currency_code,
                    })
                  : t("cart")}
              </span>
              <div className="cart-badge">{totalItems}</div>
            </button>
          </ActiveNavLink>
        </Drawer.Trigger>
        <Drawer.Content
          className="font-sans z-50 rounded-[20px] m-[35px] p-0 inset-y-0 sm:right-0 bg-[#F1FAF7] flex flex-col justify-between min-h-[calc(100vh-70px)] max-w-[400px] w-full shadow-xl"
          onMouseEnter={cancelTimer}
        >
          <Drawer.Header className="flex self-center">
            <Drawer.Title className="text-white font-bold text-[24px]">
              {/*{totalItems > 0*/}
              {/*  ? t("youHaveItemsInCart", { count: totalItems })*/}
              {/*  : t("emptyCart")}*/}
              My cart
            </Drawer.Title>
          </Drawer.Header>
          {cart?.approvals && cart.approvals.length > 0 && (
            <div className="p-4">
              <ApprovalStatusBanner cart={cart} />
            </div>
          )}
          {/* {promotions.length > 0 && (
            <div className="p-4">
              <AppliedPromotions promotions={promotions} />
            </div>
          )}*/}
          <div className="flex flex-col gap-y-4 h-full self-stretch justify-between overflow-auto">
            {cart && cart.items && (
              <>
                <ItemsTemplate
                  cart={cart}
                  isSideCart
                  showBorders={false}
                  showTotal={false}
                />
                <div className="flex flex-col gap-y-3 w-full p-4">
                  {cart && freeShippingPrices && (
                    <FreeShippingPriceNudge
                      variant="inline"
                      cart={cart}
                      freeShippingPrices={freeShippingPrices}
                    />
                  )}
                  <div className="flex justify-between">
                    <Text className="text-[#05295E] font-bold text-[20px]">{t("subtotal")}</Text>
                    <Text className="text-[#05295E] font-bold text-[20px]">
                      {subtotal} $

                      {/*{convertToLocale({*/}
                      {/*  amount: subtotal,*/}
                      {/*  currency_code: cart?.currency_code,*/}
                      {/*})}*/}
                    </Text>
                  </div>
                  <div className="flex flex-col gap-y-2">
                    <LocalizedClientLink href="/cart">
                      <Button
                        variant="transparent"
                        className="w-full border border-[#00667B] font-sans text-[20px] font-bold"
                        size="large"
                      >
                        {t("viewCart")}
                      </Button>
                    </LocalizedClientLink>

                    {/*...... Log in to checkout btn .....*/}
                    {!customer && (
                      <Button
                        className="!text-[white] w-full bg-gradient-to-r from-[#00D05D] to-[#04AD9F] border border-[#00667B] disabled:from-gray-500 disabled:to-gray-600 font-bold text-[20px] py-3 rounded-full transition-all duration-200 hover:opacity-75 disabled:scale-100 disabled:cursor-not-allowed"
                        size="large"
                        disabled={totalItems === 0 || spendLimitExceeded}
                      >
                        {t(
                          spendLimitExceeded
                            ? "spendingLimitExceeded"
                            : "logInToCheckout"
                        )}
                      </Button>
                    )}

                    {/*<LocalizedClientLink href={checkoutPath}>
                      <Button
                        className="w-full"
                        size="large"
                        disabled={totalItems === 0 || spendLimitExceeded}
                      >
                        <LockClosedSolidMini />
                        {customer
                          ? spendLimitExceeded
                            ? t("spendingLimitExceeded")
                            : t("secureCheckout")
                          : t("logInToCheckout")}
                      </Button>
                    </LocalizedClientLink>*/}
                    {spendLimitExceeded && (
                      <div className="flex items-center gap-x-2 bg-gray-600/30 p-3 rounded-md shadow-borders-base">
                        <ExclamationCircle className="text-orange-500 w-fit overflow-visible" />
                        <p className="text-white text-xs">
                          {t("spendingLimitMessage")}
                        </p>
                      </div>
                    )}
                  </div>
                </div>
              </>
            )}
          </div>
        </Drawer.Content>
      </Drawer>
    </>
  )
}

export default CartDrawer
