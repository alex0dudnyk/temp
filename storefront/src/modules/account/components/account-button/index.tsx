import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import User from "@/modules/common/icons/user"
import { B2BCustomer } from "@/types/global"

export default async function AccountButton({
  customer,
}: {
  customer: B2BCustomer | null
}) {
      return (
      <LocalizedClientLink className="hover:text-green-300 transition-colors duration-200" href="/account">
        <button className="flex gap-2 items-center text-white hover:text-green-300 transition-colors duration-200 px-3 py-2 rounded-lg hover:bg-green-700/20">
          <User className="w-5 h-5" />
          <span className="text-sm">
            {customer ? customer.first_name : "Log In"}
          </span>
        </button>
      </LocalizedClientLink>
    )
}
