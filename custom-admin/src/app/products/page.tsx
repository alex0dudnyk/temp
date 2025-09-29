'use client';

import { medusaFetch } from '@/lib/medusa-client';
import { Badge, Box, Button, Container, Flex, HStack, Heading, Image, Spinner, Table, Text, VStack } from '@chakra-ui/react';
import { AdminProduct } from '@medusajs/types';
import { useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';

// pagination and search is commented, need a future feature to add it back

export default function ProductsPage() {
  const router = useRouter();
  const [products, setProducts] = useState<AdminProduct[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  // const [q, setQ] = useState("");
  const [limit, setLimit] = useState(20);
  const [offset, setOffset] = useState(0);
  const [count, setCount] = useState(0);

  useEffect(() => {
    async function fetchProducts() {
      try {
        const params = new URLSearchParams();
        params.set('fields', '*variants,*variants.prices,*images');
        params.set('limit', String(limit));
        params.set('offset', String(offset));
        // if (q) params.set('q', q);

        const response: any = await medusaFetch(`/store/vendor/products?${params.toString()}`);
        setProducts((response?.products || []) as AdminProduct[]);
        setCount(response?.count || 0);
      } catch (err) {
        setError(err instanceof Error ? err.message : 'Failed to fetch products');
      } finally {
        setLoading(false);
      }
    }

    fetchProducts();
  }, [
    router,
    // q,
    limit,
    offset
  ]);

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
{/*
        <HStack>
          <Input placeholder="Search products..." value={q} onChange={(e) => { setOffset(0); setQ(e.target.value); }} />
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

        <HStack justify="space-between">
          <Button disabled={offset === 0} onClick={() => setOffset(Math.max(0, offset - limit))}>Prev</Button>
          <Text>Showing {products.length} of {count}</Text>
          <Button disabled={offset + products.length >= count} onClick={() => setOffset(offset + limit)}>Next</Button>
        </HStack>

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
