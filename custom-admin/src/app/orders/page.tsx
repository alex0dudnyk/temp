'use client';

import { medusaFetch } from '@/lib/medusa-client';
import { Badge, Box, Button, Container, Flex, HStack, Heading, Spinner, Table, Text, VStack } from '@chakra-ui/react';
import { AdminOrder } from '@medusajs/types';
import { useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';

export default function OrdersPage() {
  const router = useRouter();
  const [orders, setOrders] = useState<AdminOrder[]>([]);
  const [commissionPercentage, setCommissionPercentage] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [q, setQ] = useState("");
  const [limit, setLimit] = useState(20);
  const [offset, setOffset] = useState(0);
  const [count, setCount] = useState(0);

  useEffect(() => {
    async function fetchOrders() {
      try {
        // Optional: commission can be fetched later from a dedicated endpoint if needed
        setCommissionPercentage(null);

        const params = new URLSearchParams();
        params.set('fields', 'total,currency_code,display_id,*customer,*payment_collections,*fulfillments,*items,*summary,created_at');
        params.set('limit', String(limit));
        params.set('offset', String(offset));
        if (q) params.set('q', q);

        const response: any = await medusaFetch(`/store/vendor/orders?${params.toString()}`);
        setOrders((response?.orders || []) as AdminOrder[]);
        setCount(response?.count || 0);
      } catch (err) {
        console.error('Error fetching orders:', err);
        setError(err instanceof Error ? err.message : 'Failed to fetch orders');
      } finally {
        setLoading(false);
      }
    }

    fetchOrders();
  }, [q, limit, offset]);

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

  const getCustomerName = (order: AdminOrder) => {
    if (!order.customer) return 'Guest';
    const firstName = order.customer.first_name || '';
    const lastName = order.customer.last_name || '';
    return `${firstName} ${lastName}`.trim() || order.customer.email || 'Guest';
  };

  const formatAmount = (amount: number, currencyCode: string) => {
    return `${amount} ${currencyCode.toUpperCase()}`;
  };

  const calculateCommission = (orderTotal: number) => {
    if (!commissionPercentage) return null;
    return Math.round(orderTotal * commissionPercentage) / 100;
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

  if (loading) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Spinner size="lg" />
          <Text>Loading orders...</Text>
        </VStack>
      </Flex>
    );
  }

  if (error) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text color="red.500" fontSize="xl" fontWeight="semibold">
            {error === 'No sales channel assigned' ? 'Access Restricted' : 'Error loading orders'}
          </Text>
          <Text color="gray.600" textAlign="center">
            {error === 'No sales channel assigned'
              ? 'You need to be assigned to a sales channel to view orders. Please contact your administrator.'
              : error
            }
          </Text>
        </VStack>
      </Flex>
    );
  }

  return (
    <Container maxW="7xl" py={8}>
      <VStack gap={6} align="stretch">
        <Heading size="lg" textAlign="center" color="gray.700">
          Orders Management
        </Heading>
        {/* TODO: fix search */}
        {/* <HStack>
          <Input placeholder="Search orders..." value={q} onChange={(e) => { setOffset(0); setQ(e.target.value); }} />
          <Button onClick={() => { setOffset(0); }}>Search</Button>
        </HStack> */}

        <Box
          w="100%"
          maxH="700px"
          overflowY="auto"
          borderWidth={1}
          borderRadius="lg"
          shadow="lg"
          bg="white"
        >
          <Table.Root size="md" variant="outline">
            <Table.Header position="sticky" top={0} bg="gray.50" zIndex={1}>
              <Table.Row>
                <Table.ColumnHeader width="120px" textAlign="center">
                  Order #
                </Table.ColumnHeader>
                <Table.ColumnHeader width="160px" textAlign="center">
                  Date
                </Table.ColumnHeader>
                <Table.ColumnHeader textAlign="left">
                  Customer
                </Table.ColumnHeader>
                <Table.ColumnHeader width="120px" textAlign="center">
                  Payment
                </Table.ColumnHeader>
                <Table.ColumnHeader width="120px" textAlign="center">
                  Fulfillment
                </Table.ColumnHeader>
                <Table.ColumnHeader width="140px" textAlign="center">
                  Order Total
                </Table.ColumnHeader>
                <Table.ColumnHeader width="140px" textAlign="center">
                  Commission
                </Table.ColumnHeader>
              </Table.Row>
            </Table.Header>
            <Table.Body>
              {orders.map((order) => (
                <Table.Row
                  key={order.id}
                  _hover={{ bg: "gray.50" }}
                  cursor="pointer"
                  onClick={() => router.push(`/orders/${order.id}`)}
                >
                  {/* Order Number */}
                  <Table.Cell textAlign="center">
                    <Text fontFamily="mono" fontWeight="semibold">
                      #{order.display_id}
                    </Text>
                  </Table.Cell>

                  {/* Date */}
                  <Table.Cell textAlign="center">
                    <Text fontSize="sm">
                      {formatDate(order.created_at)}
                    </Text>
                  </Table.Cell>

                  {/* Customer */}
                  <Table.Cell>
                    <VStack align="start" gap={1}>
                      <Text fontWeight="semibold" fontSize="sm">
                        {getCustomerName(order)}
                      </Text>
                      <Text fontSize="xs" color="gray.500">
                        {order.email}
                      </Text>
                    </VStack>
                  </Table.Cell>

                  {/* Payment Status */}
                  <Table.Cell textAlign="center">
                    <Badge
                      colorPalette={getPaymentStatusColor(order.payment_collections.length > 0 ? order.payment_collections[0].status : 'No Payments Yet')}
                      variant="solid"
                      textTransform="capitalize"
                    >
                      {order.payment_collections.length > 0 ? order.payment_collections[0].status : 'No Payments Yet'}
                    </Badge>
                  </Table.Cell>

                  {/* Fulfillment Status */}
                  <Table.Cell textAlign="center">
                    <Badge
                      variant="solid"
                      textTransform="capitalize"
                    >
                      {order.fulfillments.length > 0 ? order.fulfillments[0].provider_id : 'No Fulfillment Yet'}
                    </Badge>
                  </Table.Cell>

                  {/* Order Total */}
                  <Table.Cell textAlign="center">
                    <VStack gap={0}>
                      <Text fontWeight="bold" fontSize="lg">
                        {formatAmount(order.total, order.currency_code)}
                      </Text>
                    </VStack>
                  </Table.Cell>

                  {/* Commission */}
                  <Table.Cell textAlign="center">
                    {(() => {
                      const commission = calculateCommission(order.total);
                      return commission ? (
                        <VStack gap={0}>
                          <Text fontWeight="bold" fontSize="lg" color="green.600">
                            {commission.toFixed(2)}
                          </Text>
                        </VStack>
                      ) : (
                        <Text fontSize="sm" color="gray.400">
                          No commission
                        </Text>
                      );
                    })()}
                  </Table.Cell>
                </Table.Row>
              ))}
            </Table.Body>
          </Table.Root>
        </Box>

        <HStack justify="space-between">
          <Button disabled={offset === 0} onClick={() => setOffset(Math.max(0, offset - limit))}>Prev</Button>
          <Text>Showing {orders.length} of {count}</Text>
          <Button disabled={offset + orders.length >= count} onClick={() => setOffset(offset + limit)}>Next</Button>
        </HStack>

        {orders.length === 0 && (
          <Flex justify="center" align="center" minH="200px">
            <VStack gap={2}>
              <Text fontSize="lg" color="gray.500">No orders found</Text>
              <Text fontSize="sm" color="gray.400">Orders will appear here when customers place them</Text>
            </VStack>
          </Flex>
        )}
      </VStack>
    </Container>
  );
}
