'use client';

import { medusa } from '@/lib/medusa-client';
import { salesChannelStore } from '@/lib/sales-channel-store';
import { Badge, Box, Container, Flex, Heading, Image, Spinner, Table, Text, VStack } from '@chakra-ui/react';
import { AdminProduct } from '@medusajs/types';
import { useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';
export default function ProductsPage() {
  const router = useRouter();
  const [products, setProducts] = useState<AdminProduct[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    async function fetchProducts() {
      try {
        const salesChannelId = await salesChannelStore.getCurrentUserSalesChannelId();

        console.log('salesChannelId', salesChannelId);

        // Block access if no sales channel assigned
        if (!salesChannelId) {
          setError('No sales channel assigned');
          setLoading(false);
          return;
        }

        const queryParams: any = {
          fields: '*variants,*variants.prices,*images',
          limit: 50,
          sales_channel_id: [salesChannelId]
        };

        const response = await medusa.admin.product.list(queryParams);

        setProducts(response.products as AdminProduct[]);
      } catch (err) {
        setError(err instanceof Error ? err.message : 'Failed to fetch products');
      } finally {
        setLoading(false);
      }
    }

    fetchProducts();
  }, [router]);

  const getProductPrice = (product: AdminProduct) => {
    if (!product.variants || product.variants.length === 0) return null;

    const firstVariant = product.variants[0];
    if (!firstVariant.prices || firstVariant.prices.length === 0) return null;

    const price = firstVariant.prices[0];
    return {
      amount: price.amount / 100,
      currency: price.currency_code.toUpperCase()
    };
  };


  const getStatusColor = (status: string) => {
    switch (status) {
      case 'published': return 'green';
      case 'draft': return 'yellow';
      case 'proposed': return 'blue';
      case 'rejected': return 'red';
      default: return 'gray';
    }
  };



  if (loading) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Spinner size="lg" />
          <Text>Loading products...</Text>
        </VStack>
      </Flex>
    );
  }

  if (error) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text color="red.500" fontSize="xl" fontWeight="semibold">
            {error === 'No sales channel assigned' ? 'Access Restricted' : 'Error loading products'}
          </Text>
          <Text color="gray.600" textAlign="center">
            {error === 'No sales channel assigned'
              ? 'You need to be assigned to a sales channel to view products. Please contact your administrator.'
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
          Products Management
        </Heading>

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
                <Table.ColumnHeader width="100px" textAlign="center">
                  Image
                </Table.ColumnHeader>
                <Table.ColumnHeader textAlign="left">
                  Product Info
                </Table.ColumnHeader>
                <Table.ColumnHeader width="120px" textAlign="center">
                  Price
                </Table.ColumnHeader>
                <Table.ColumnHeader width="100px" textAlign="center">
                  Variants
                </Table.ColumnHeader>
                <Table.ColumnHeader width="120px" textAlign="center">
                  Status
                </Table.ColumnHeader>
              </Table.Row>
            </Table.Header>
            <Table.Body>
              {products.map((product) => {
                const price = getProductPrice(product);
                return (
                  <Table.Row
                    key={product.id}
                    _hover={{ bg: "gray.50" }}
                    cursor="pointer"
                    onClick={() => router.push(`/products/${product.id}`)}
                  >
                    {/* Product Image */}
                    <Table.Cell textAlign="center" p={2}>
                      <Box w="60px" h="60px" mx="auto">
                        {product.thumbnail ? (
                          <Image
                            src={product.thumbnail}
                            alt={product.title}
                            w="100%"
                            h="100%"
                            objectFit="cover"
                            borderRadius="md"
                          />
                        ) : (
                          <Box
                            w="100%"
                            h="100%"
                            bg="gray.100"
                            borderRadius="md"
                            display="flex"
                            alignItems="center"
                            justifyContent="center"
                          >
                            <Text fontSize="xs" color="gray.500">No Image</Text>
                          </Box>
                        )}
                      </Box>
                    </Table.Cell>

                    {/* Product Info */}
                    <Table.Cell>
                      <VStack align="start" gap={1}>
                        <Text fontWeight="semibold" fontSize="md">
                          {product.title}
                        </Text>
                        <Text fontSize="sm" color="gray.600" fontFamily="mono">
                          {product.handle}
                        </Text>
                        <Text fontSize="xs" color="gray.500">
                          ID: {product.id}
                        </Text>
                      </VStack>
                    </Table.Cell>

                    {/* Price */}
                    <Table.Cell textAlign="center">
                      {price ? (
                        <VStack gap={0}>
                          <Text fontWeight="bold" fontSize="lg">
                            {price.amount}
                          </Text>
                          <Text fontSize="xs" color="gray.500">
                            {price.currency}
                          </Text>
                        </VStack>
                      ) : (
                        <Text fontSize="sm" color="gray.400">
                          No price
                        </Text>
                      )}
                    </Table.Cell>

                    {/* Variants Count */}
                    <Table.Cell textAlign="center">
                      <Badge colorPalette="blue" variant="outline">
                        {product.variants?.length || 0} variants
                      </Badge>
                    </Table.Cell>

                                        {/* Status */}
                    <Table.Cell textAlign="center">
                      <Badge
                        colorPalette={getStatusColor(product.status)}
                        variant="solid"
                        textTransform="capitalize"
                      >
                        {product.status}
                      </Badge>
                    </Table.Cell>
                  </Table.Row>
                );
              })}
            </Table.Body>
          </Table.Root>
        </Box>

        {products.length === 0 && (
          <Flex justify="center" align="center" minH="200px">
            <VStack gap={2}>
              <Text fontSize="lg" color="gray.500">No products found</Text>
              <Text fontSize="sm" color="gray.400">Create your first product to get started</Text>
            </VStack>
          </Flex>
        )}
      </VStack>
    </Container>
  );
}
