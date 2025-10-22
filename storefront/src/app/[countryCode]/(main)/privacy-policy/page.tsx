import { Metadata } from "next"
import PolicyTemplate from "@/modules/terms/templates/policy-template"

export const metadata: Metadata = {
  title: "Terms Of Service",
  description: "Read our terms of service",
}

export default function TermsPage() {

  return (
    <div
      className="px-4 small:px-0 min-h-[calc(100vh-85px)] page-background pt-[200px]"
      data-testid="about-page"
    >
      <PolicyTemplate />
    </div>
  )
}