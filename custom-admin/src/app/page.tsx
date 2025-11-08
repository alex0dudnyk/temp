import { getCustomer } from "@/lib/data/customer";
import { redirect } from "next/navigation";
import HomePage from "./_components/HomePage";

export default async function Home() {
  const customer = await getCustomer();

  if (!customer) {
    redirect("/login");
  }

  return <HomePage />;
}
