import { Text } from "@medusajs/ui"

export default async function Footer() {

  return (
    <footer>
      <div className="content-container flex flex-col w-full">
          <Text className="text-small">
            © {new Date().getFullYear()} Gaming Coins. All rights reserved.
          </Text>
      </div>
    </footer>
  )
}
