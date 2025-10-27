import { retrieveCustomer } from "@/lib/data/customer"
import AccountLayout from "@/modules/account/templates/account-layout"
import Image from "next/image"

export default async function AccountPageLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const customer = await retrieveCustomer().catch(() => null)

  return (
    <div className="min-h-[calc(100vh-94px)] page-background pt-[160px]">
      <AccountLayout customer={customer}>{children}</AccountLayout>
    </div>
  )
}
