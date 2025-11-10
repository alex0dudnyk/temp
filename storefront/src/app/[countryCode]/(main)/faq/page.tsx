import FAQTemplate from "@/modules/terms/templates/faq-template"
import { Metadata } from "next"

export const metadata: Metadata = {
  title: "Terms Of Service",
  description: "Read our terms of service",
}

export default function FAQPage() {
  return (
    <div
      className="px-4 small:px-0 min-h-[calc(100vh-145px)] page-background pt-[200px]"
      data-testid="about-page"
    >
      <FAQTemplate />
    </div>
  )
}
