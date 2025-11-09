import { getCustomer } from "@/lib/data/customer";
import { redirect } from "next/navigation";
import ProductsPageContent from "./_components/ProductsPageContent";

export default async function ProductsPage() {
  const customer = await getCustomer();

  if (!customer) {
    redirect("/login");
  }

  return <ProductsPageContent />;
}
