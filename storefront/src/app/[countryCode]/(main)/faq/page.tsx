import { Metadata } from "next"
import FAQTemplate from "@/modules/terms/templates/faq-template"

export const metadata: Metadata = {
  title: "Terms Of Service",
  description: "Read our terms of service",
}

export default function FAQPage() {

  return (
    <div
      className="px-4 small:px-0 min-h-screen page-background pt-[200px]"
      data-testid="about-page"
    >
      <FAQTemplate />
    </div>
  )
}