import { listCategories } from "@/lib/data/categories"
import { listCollections } from "@/lib/data/collections"
import { Text, clx } from "@medusajs/ui"

import LocalizedClientLink from "@/modules/common/components/localized-client-link"

export default async function Footer() {
  const { collections } = await listCollections({
    offset: "0",
    limit: "6",
  })
  const product_categories = await listCategories({
    offset: 0,
    limit: 6,
  })

  return (
    <footer className="bg-black/80 text-white w-full">
      {/* Top Section with Copyright */}
              <div className="py-8 bg-gradient-to-r from-blue-900 to-black">
          <div className="max-w-7xl mx-auto px-6 flex justify-start text-gray-400">
            <span className="text-lg">© 2025 Gaming Coins. All rights reserved.</span>
          </div>
        </div>
    </footer>
  )
}
