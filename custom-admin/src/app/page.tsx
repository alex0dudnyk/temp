import { getCustomer } from "@/lib/data/customer";
import { redirect } from "next/navigation";

export default async function Home() {
  const customer = await getCustomer();

  if (!customer) {
    redirect("/login");
  } else {
    redirect("/products");
  }
}
