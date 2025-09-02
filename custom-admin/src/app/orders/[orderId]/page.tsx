'use client';

import { medusa } from '@/lib/medusa-client';
import { salesChannelStore } from '@/lib/sales-channel-store';
import {
  Badge,
  Box,
  Button,
  Container,
  Flex,
  Grid,
  GridItem,
  HStack,
  Heading,
  Spinner,
  Table,
  Text,
  VStack
} from '@chakra-ui/react';
import { useParams, useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';

import { AdminOrder } from '@medusajs/types';

export default function OrderDetailPage() {
  const router = useRouter();
  const params = useParams();
  const orderId = params?.orderId as string;

  const [order, setOrder] = useState<AdminOrder | null>(null);
  const [commissionPercentage, setCommissionPercentage] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!orderId) return;

    async function fetchOrder() {
      try {
        // Get commission percentage
        const commission = await salesChannelStore.getCurrentUserCommissionPercentage();
        setCommissionPercentage(commission);

        const response = await medusa.admin.order.retrieve(orderId, {
          fields: 'total,currency_code,display_id,discount_total,tax_total,discount_tax_total,subtotal,shipping_total,*customer,*payment_collections,*payment_collections.payments,*fulfillments,*items,*items.variant,*items.product,*summary,*shipping_address,*billing_address'
        });

        setOrder(response.order);
      } catch (err) {
        console.error('Error fetching order:', err);
        setError(err instanceof Error ? err.message : 'Failed to fetch order details');
      } finally {
        setLoading(false);
      }
    }

    fetchOrder();
  }, [orderId]);

  // Helper functions
  const formatDate = (dateString: string | Date) => {
    const date = new Date(dateString);
    return date.toLocaleDateString('uk-UA', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit'
    });
  };

  const formatAmount = (amount: number, currencyCode: string) => {
    return `${amount} ${currencyCode.toUpperCase()}`;
  };

  const getCustomerName = (order: AdminOrder) => {
    if (!order.customer) return 'Guest';
    const firstName = order.customer.first_name || '';
    const lastName = order.customer.last_name || '';
    return `${firstName} ${lastName}`.trim() || order.customer.email || 'Guest';
  };

  const getPaymentStatusColor = (status: string) => {
    switch (status) {
      case 'captured': return 'green';
      case 'pending': return 'yellow';
      case 'canceled': return 'red';
      case 'requires_action': return 'blue';
      default: return 'gray';
    }
  };

  const getFulfillmentStatusColor = (status: string) => {
    switch (status) {
      case 'shipped': return 'green';
      case 'fulfilled': return 'blue';
      case 'partially_fulfilled': return 'yellow';
      case 'not_fulfilled': return 'gray';
      case 'canceled': return 'red';
      default: return 'gray';
    }
  };

  const getOrderStatusColor = (status: string) => {
    switch (status) {
      case 'completed': return 'green';
      case 'pending': return 'yellow';
      case 'canceled': return 'red';
      case 'requires_action': return 'blue';
      default: return 'gray';
    }
  };

  if (loading) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Spinner size="lg" />
          <Text>Loading order details...</Text>
        </VStack>
      </Flex>
    );
  }

  if (error) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text color="red.500" fontSize="lg">Error loading order</Text>
          <Text color="gray.600">{error}</Text>
          <Button onClick={() => router.push('/orders')}>
            Back to Orders
          </Button>
        </VStack>
      </Flex>
    );
  }

  if (!order) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text fontSize="lg" color="gray.500">Order not found</Text>
          <Button onClick={() => router.push('/orders')}>
            Back to Orders
          </Button>
        </VStack>
      </Flex>
    );
  }

  return (
    <Container maxW="7xl" py={8}>
      <VStack gap={6} align="stretch">
        {/* Header */}
        <HStack justify="space-between" align="center">
          <Button onClick={() => router.push('/orders')} variant="outline">
            ← Back to Orders
          </Button>

          <HStack gap={4}>
            <Badge
              colorPalette={getOrderStatusColor(order.status)}
              variant="solid"
              textTransform="capitalize"
              fontSize="sm"
              px={3}
              py={1}
            >
              {order.status}
            </Badge>
          </HStack>
        </HStack>

        {/* Order Overview */}
        <Grid templateColumns={{ base: "1fr", md: "1fr 1fr" }} gap={6}>
          {/* Order Info */}
          <GridItem>
            <Box
              borderWidth={1}
              borderRadius="lg"
              shadow="md"
              bg="white"
              p={6}
            >
              <VStack align="start" gap={4}>
                <Heading size="md" color="gray.700">
                  Order #{order.display_id}
                </Heading>

                <VStack align="start" gap={2}>
                  <Text fontSize="sm" color="gray.600">
                    <strong>Order ID:</strong> {order.id}
                  </Text>
                  <Text fontSize="sm" color="gray.600">
                    <strong>Created:</strong> {formatDate(order.created_at)}
                  </Text>
                  <Text fontSize="sm" color="gray.600">
                    <strong>Currency:</strong> {order.currency_code.toUpperCase()}
                  </Text>
                </VStack>

                <VStack align="start" gap={2}>
                  <HStack gap={4}>
                    <Text fontSize="sm"><strong>Payment Status:</strong></Text>
                    <Badge colorPalette={getPaymentStatusColor(order.payment_status)}>
                      {order.payment_status}
                    </Badge>
                  </HStack>
                  <HStack gap={4}>
                    <Text fontSize="sm"><strong>Fulfillment Status:</strong></Text>
                    <Badge colorPalette={getFulfillmentStatusColor(order.fulfillment_status)}>
                      {order.fulfillment_status.replace('_', ' ')}
                    </Badge>
                  </HStack>
                </VStack>
              </VStack>
            </Box>
          </GridItem>

          {/* Customer Info */}
          <GridItem>
            <Box
              borderWidth={1}
              borderRadius="lg"
              shadow="md"
              bg="white"
              p={6}
            >
              <VStack align="start" gap={4}>
                <Heading size="md" color="gray.700">
                  Customer Information
                </Heading>

                <VStack align="start" gap={2}>
                  <Text fontSize="sm">
                    <strong>Name:</strong> {getCustomerName(order)}
                  </Text>
                  <Text fontSize="sm">
                    <strong>Email:</strong> {order.email || 'No email'}
                  </Text>
                  {order.customer?.phone && (
                    <Text fontSize="sm">
                      <strong>Phone:</strong> {order.customer.phone}
                    </Text>
                  )}
                </VStack>

                {order.shipping_address && (
                  <Box>
                    <Text fontSize="sm" fontWeight="semibold" mb={2}>Shipping Address:</Text>
                    <Text fontSize="sm" color="gray.600">
                      {order.shipping_address.first_name} {order.shipping_address.last_name}<br/>
                      {order.shipping_address.address_1}<br/>
                      {order.shipping_address.address_2 && `${order.shipping_address.address_2}\n`}
                      {order.shipping_address.city}, {order.shipping_address.postal_code}<br/>
                      {order.shipping_address.country_code?.toUpperCase()}
                    </Text>
                  </Box>
                )}
              </VStack>
            </Box>
          </GridItem>
        </Grid>

        {/* Order Items */}
        <Box
          borderWidth={1}
          borderRadius="lg"
          shadow="md"
          bg="white"
          overflow="hidden"
        >
          <Box p={4} bg="gray.50" borderBottomWidth={1}>
            <Heading size="md" color="gray.700">
              Order Items ({order.items?.length || 0})
            </Heading>
          </Box>

          {order.items && order.items.length > 0 ? (
            <Box overflowX="auto">
              <Table.Root size="md" variant="outline">
                <Table.Header>
                  <Table.Row>
                    <Table.ColumnHeader>Product</Table.ColumnHeader>
                    <Table.ColumnHeader textAlign="center">Quantity</Table.ColumnHeader>
                    <Table.ColumnHeader textAlign="center">Unit Price</Table.ColumnHeader>
                    <Table.ColumnHeader textAlign="center">Total</Table.ColumnHeader>
                  </Table.Row>
                </Table.Header>
                <Table.Body>
                  {order.items.map((item) => (
                    <Table.Row key={item.id}>
                      <Table.Cell>
                        <VStack align="start" gap={1}>
                          <Text fontWeight="semibold">
                            {item.product_title || 'Unknown Product'}
                          </Text>
                          <Text fontSize="xs" color="gray.500">
                            {item.variant_title || 'Default Variant'}
                          </Text>
                          <Text fontSize="xs" color="gray.500" fontFamily="mono">
                            SKU: {item.variant_sku || 'N/A'}
                          </Text>
                        </VStack>
                      </Table.Cell>

                      <Table.Cell textAlign="center">
                        <Text fontWeight="semibold">
                          {item.quantity}
                        </Text>
                      </Table.Cell>

                      <Table.Cell textAlign="center">
                        <Text>
                          {formatAmount(item.unit_price, order.currency_code)}
                        </Text>
                      </Table.Cell>

                      <Table.Cell textAlign="center">
                        <Text fontWeight="bold">
                          {formatAmount(item.total, order.currency_code)}
                        </Text>
                      </Table.Cell>
                    </Table.Row>
                  ))}
                </Table.Body>
              </Table.Root>
            </Box>
          ) : (
            <Flex justify="center" align="center" minH="100px">
              <Text color="gray.500">No items in this order</Text>
            </Flex>
          )}
        </Box>

        {/* Order Totals */}
        <Box
          borderWidth={1}
          borderRadius="lg"
          shadow="md"
          bg="white"
          p={6}
          maxW="400px"
          ml="auto"
        >
          <VStack align="stretch" gap={2}>
            <Heading size="md" color="gray.700" mb={2}>
              Order Summary
            </Heading>

            <HStack justify="space-between">
              <Text>Subtotal:</Text>
              <Text>{formatAmount(order.subtotal, order.currency_code)}</Text>
            </HStack>

            <HStack justify="space-between">
              <Text>Shipping:</Text>
              <Text>{formatAmount(order.shipping_total, order.currency_code)}</Text>
            </HStack>

            <HStack justify="space-between">
              <Text>Tax:</Text>
              <Text>{formatAmount(order.tax_total, order.currency_code)}</Text>
            </HStack>

            {order.discount_total > 0 && (
              <HStack justify="space-between">
                <Text color="green.600">Discount:</Text>
                <Text color="green.600">-{formatAmount(order.discount_total, order.currency_code)}</Text>
              </HStack>
            )}

            <Box borderTopWidth={1} pt={2}>
              <HStack justify="space-between">
                <Text fontSize="lg" fontWeight="bold">Total:</Text>
                <Text fontSize="lg" fontWeight="bold">
                  {formatAmount(order.total, order.currency_code)}
                </Text>
              </HStack>

              {commissionPercentage && (
                <HStack justify="space-between" mt={2} pt={2} borderTopWidth={1}>
                  <Text fontSize="md" fontWeight="semibold" color="green.600">Commission:</Text>
                  <Text fontSize="md" fontWeight="semibold" color="green.600">
                    {salesChannelStore.calculateCommission(order.total, commissionPercentage).toFixed(2)} {order.currency_code.toUpperCase()}
                  </Text>
                </HStack>
              )}
            </Box>
          </VStack>
        </Box>
      </VStack>
    </Container>
  );
}
