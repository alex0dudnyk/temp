import { getCustomer } from "@/lib/data/customer";
import { redirect } from "next/navigation";
import OrdersPageContent from "./_components/OrdersPageContent";

export default async function OrdersPage() {
  const customer = await getCustomer();

  if (!customer) {
    redirect("/login");
  }

  return <OrdersPageContent />;
}
