import { defineRouteConfig } from "@medusajs/admin-sdk"
import { Container, Heading } from "@medusajs/ui"

const TestRoute = () => {
  return (
    <Container>
      <Heading level="h1">Test Route</Heading>
      <p>This is a test admin route.</p>
    </Container>
  )
}

export const config = defineRouteConfig({
  label: "Test",
})

export default TestRoute