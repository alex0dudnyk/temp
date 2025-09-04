import { listRegions } from "@/lib/data/regions"
import GamingHome from "@/modules/home/components/gaming-home"
import { Metadata } from "next"

export const dynamicParams = true

export const metadata: Metadata = {
  title: "Gaming coins",
  description:
    "Easy buying of gaming coins. Buy gaming coins online.",
}

export async function generateStaticParams() {
  try {
    const countryCodes = await listRegions().then(
      (regions) =>
        regions
          ?.map((r) => r.countries?.map((c) => c.iso_2))
          .flat()
          .filter(Boolean) as string[]
    )
    return countryCodes.map((countryCode) => ({ countryCode }))
  } catch (error) {
    // Fallback for development when API is not available
    console.warn("Could not fetch regions, using fallback country codes:", error)
    return [
      { countryCode: "us" },
      { countryCode: "ae" },
      { countryCode: "sa" },
      { countryCode: "de" },
      { countryCode: "fr" },
      { countryCode: "uk" }
    ]
  }
}

export default async function Home(props: {
  params: Promise<{ countryCode: string }>
}) {
  const params = await props.params

  const { countryCode } = params

  return <GamingHome countryCode={countryCode} />
}
