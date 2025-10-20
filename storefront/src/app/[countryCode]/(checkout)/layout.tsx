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
