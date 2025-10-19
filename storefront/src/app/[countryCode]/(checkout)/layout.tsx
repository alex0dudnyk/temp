import MedusaCTA from "@/modules/layout/components/medusa-cta"
import { NavigationHeader } from "@/modules/layout/templates/nav"

export default function CheckoutLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <div className="mb-2 w-full relative small:min-h-screen">
        <NavigationHeader />
      {/*<div className="h-16">
        <nav className="flex h-full items-center content-container justify-between">
          <LocalizedClientLink className="hover:text-blue-300" href="/">
            <h1 className="text-base font-medium flex items-center text-white">
              <LogoIcon className="inline mr-2" />
              Gaming coins
            </h1>
          </LocalizedClientLink>
        </nav>
      </div>*/}
      <div
        className="relative page-background pt-[100px]"
        data-testid="checkout-container"
      >
        {children}
      </div>
      <div className="py-4 w-full flex items-center justify-center">
        <MedusaCTA />
      </div>
    </div>
  )
}
