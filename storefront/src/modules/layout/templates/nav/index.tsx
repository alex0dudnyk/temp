import { retrieveCart } from "@/lib/data/cart"
import { retrieveCustomer } from "@/lib/data/customer"
import { getSocialLinks } from "@/lib/data/social-links"
import AccountButton from "@/modules/account/components/account-button"
import CartButton from "@/modules/cart/components/cart-button"
import SkeletonAccountButton from "@/modules/skeletons/components/skeleton-account-button"
import SkeletonCartButton from "@/modules/skeletons/components/skeleton-cart-button"
import { NavClient } from "@/modules/layout/components/nav-client"
import { Suspense } from "react"

export async function NavigationHeader() {
  const customer = await retrieveCustomer().catch(() => null)
  const cart = await retrieveCart().catch(() => null)
  const socialLinks = await getSocialLinks().catch(() => null)

  return (
    <NavClient customer={customer} cart={cart} socialLinks={socialLinks}>
      <div className="flex items-center gap-5">
        <Suspense fallback={<SkeletonAccountButton />}>
          <AccountButton customer={customer} />
        </Suspense>

        <Suspense fallback={<SkeletonCartButton />}>
          <CartButton />
        </Suspense>
      </div>
    </NavClient>
  )
}
