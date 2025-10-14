import { defineWidgetConfig } from "@medusajs/admin-sdk"
import { Container, Heading, Text } from "@medusajs/ui"

const OrderItemsCredentialsWidget = ({ data }: { data: any }) => {
  const order = data
  if (!order?.items?.length) return null

  const itemsWithCreds = order.items.filter(
    (item: any) =>
      item?.metadata?.account_login ||
      item?.metadata?.account_password ||
      item?.metadata?.backup_code_1 ||
      item?.metadata?.backup_code_2 ||
      item?.metadata?.backup_code_3
  )

  if (!itemsWithCreds.length) return null

  return (
    <Container>
      <Heading level="h2">Customer Account Credentials</Heading>
      <div className="flex flex-col gap-y-4 mt-2">
        {itemsWithCreds.map((item: any) => (
          <div key={item.id} className="border-t pt-3">
            <Text className="font-medium">{item.product_title}</Text>
            {item?.variant_title ? (
              <Text className="text-ui-fg-subtle">{item.variant_title}</Text>
            ) : null}
            <div className="mt-2 grid grid-cols-1 md:grid-cols-2 gap-2">
              {item?.metadata?.account_login ? (
                <Text>Login: {String(item.metadata.account_login)}</Text>
              ) : null}
              {item?.metadata?.account_password ? (
                <Text>Password: {String(item.metadata.account_password)}</Text>
              ) : null}
              {item?.metadata?.backup_code_1 ? (
                <Text>Backup code 1: {String(item.metadata.backup_code_1)}</Text>
              ) : null}
              {item?.metadata?.backup_code_2 ? (
                <Text>Backup code 2: {String(item.metadata.backup_code_2)}</Text>
              ) : null}
              {item?.metadata?.backup_code_3 ? (
                <Text>Backup code 3: {String(item.metadata.backup_code_3)}</Text>
              ) : null}
            </div>
          </div>
        ))}
      </div>
    </Container>
  )
}

export const config = defineWidgetConfig({
  zone: "order.details.after",
})

export default OrderItemsCredentialsWidget
