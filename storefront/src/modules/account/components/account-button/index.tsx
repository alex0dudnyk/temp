import User from "@/modules/common/icons/user"
import { B2BCustomer } from "@/types/global"
import ActiveNavLink from "@/modules/layout/components/active-nav-link"

export default async function AccountButton({
  customer,
}: {
  customer: B2BCustomer | null
}) {
  return (
    <ActiveNavLink href="/account" className="account-button">
      <button className="account-button" data-testid="account-button">
        <User />
        <span>
          {customer ? customer.first_name : "Log In"}
        </span>
      </button>
    </ActiveNavLink>
  )
}
