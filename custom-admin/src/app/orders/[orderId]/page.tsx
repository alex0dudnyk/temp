import { getCustomer } from "@/lib/data/customer";
import { redirect } from "next/navigation";
import OrderDetailPageContent from "./OrderDetailPageContent";

export default async function OrderDetailPage() {
  const customer = await getCustomer();

  if (!customer) {
    redirect("/login");
  }

  return <OrderDetailPageContent />;
}
