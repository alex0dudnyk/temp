import { Text } from "@medusajs/ui"

export default async function Footer() {
  return (
    <footer>
      <div className="content-container flex justify-center flex-col w-fit">
        <Text className="text-small">
          © {new Date().getFullYear()} Gaming Coins. All rights reserved.
        </Text>
      </div>
    </footer>
  )
}
