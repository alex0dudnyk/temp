import { getCustomer } from "@/lib/data/customer";
import { redirect } from "next/navigation";
import ProductDetailPageContent from "./ProductDetailPageContent";

export default async function ProductDetailPage() {
  const customer = await getCustomer();

  if (!customer) {
    redirect("/login");
  }

  return <ProductDetailPageContent />;
}
