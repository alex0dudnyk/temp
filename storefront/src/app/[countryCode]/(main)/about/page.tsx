import { Metadata } from "next"
import AboutTemplate from "@/modules/about/templates/about-template"

export const metadata: Metadata = {
  title: "About",
  description: "Learn more about our store",
}

export default function AboutPage() {

  return (
    <div
      className="px-4 small:px-0 h-[calc(100vh-85px)] page-background pt-[200px]"
      data-testid="about-page"
    >
      <AboutTemplate />
    </div>
  )
}