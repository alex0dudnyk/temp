'use client';

import { medusa } from '@/lib/medusa-client';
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
  Image,
  Portal,
  Select,
  Spinner,
  Table,
  Text,
  VStack,
  createListCollection
} from '@chakra-ui/react';
import { useParams, useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';

import { AdminProduct, AdminProductVariant } from '@medusajs/types';

// Create status collection for the select
const statusCollection = createListCollection({
  items: [
    { label: "Draft", value: "draft" },
    { label: "Published", value: "published" }
  ],
});

export default function ProductDetailPage() {
  const router = useRouter();
  const params = useParams();
  const productId = params?.productId as string;

  const [product, setProduct] = useState<AdminProduct | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [updating, setUpdating] = useState(false);
  const [selectedStatus, setSelectedStatus] = useState<string[]>([]);

  useEffect(() => {
    if (!productId) return;

    async function fetchProduct() {
      try {

        const response = await medusa.admin.product.retrieve(productId, {
          fields: '*variants,*variants.prices,*variants.options,*images,*options,*options.values'
        });

        setProduct(response.product);
      } catch (err) {
        console.error('Error fetching product:', err);
        setError(err instanceof Error ? err.message : 'Failed to fetch product details');
      } finally {
        setLoading(false);
      }
    }

    fetchProduct();
  }, [productId]);

  // Sync selectedStatus with product status
  useEffect(() => {
    if (product?.status) {
      setSelectedStatus([product.status]);
    }
  }, [product?.status]);


  const getVariantPrice = (variant: AdminProductVariant) => {
    if (!variant.prices || variant.prices.length === 0) return null;

    const price = variant.prices[0];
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


  const getInventoryColor = (quantity?: number, manageInventory?: boolean) => {
    if (!manageInventory) return 'blue';
    if (quantity === undefined || quantity === null) return 'gray';
    if (quantity === 0) return 'red';
    if (quantity < 10) return 'yellow';
    return 'green';
  };

  const getInventoryText = (variant: AdminProductVariant) => {
    if (!variant.manage_inventory) return 'Not tracked';
    if (variant.inventory_quantity === undefined || variant.inventory_quantity === null) return 'Unknown';
    if (variant.inventory_quantity === 0) return variant.allow_backorder ? 'Out of stock (backorder allowed)' : 'Out of stock';
    return variant.inventory_quantity.toString();
  };

  // Function to update product status
  const updateProductStatus = async (newStatus: string) => {
    if (!product || updating) return;

    setUpdating(true);
    try {
      const response = await medusa.admin.product.update(product.id, {
        status: newStatus as 'draft' | 'published' | 'proposed' | 'rejected'
      });

      // Update local state with the new product data
      setProduct(response.product);
      setSelectedStatus([newStatus]);

      console.log(`Product status updated to ${newStatus}`);

    } catch (err) {
      console.error('Error updating product status:', err);
      setError(err instanceof Error ? err.message : 'Failed to update product status');
    } finally {
      setUpdating(false);
    }
  };

  // Handle status change from select
  const handleStatusChange = (details: { value: string[] }) => {
    if (details.value.length > 0) {
      const newStatus = details.value[0];
      if (newStatus !== product?.status) {
        updateProductStatus(newStatus);
      }
    }
  };

  if (loading) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Spinner size="lg" />
          <Text>Loading product details...</Text>
        </VStack>
      </Flex>
    );
  }

  if (error) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text color="red.500" fontSize="lg">Error loading product</Text>
          <Text color="gray.600">{error}</Text>
          <Button onClick={() => router.push('/products')}>
            Back to Products
          </Button>
        </VStack>
      </Flex>
    );
  }

  if (!product) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text fontSize="lg" color="gray.500">Product not found</Text>
          <Button onClick={() => router.push('/products')}>
            Back to Products
          </Button>
        </VStack>
      </Flex>
    );
  }

  return (
    <Container maxW="7xl" py={8}>
      <VStack gap={6} align="stretch">
        {/* Header with back button and status controls */}
        <HStack justify="space-between" align="center">
          <Button onClick={() => router.push('/products')} variant="outline">
            ← Back to Products
          </Button>

          <HStack gap={4}>
            {/* Status Dropdown */}
            <Box>
              <Select.Root
                collection={statusCollection}
                value={selectedStatus}
                onValueChange={handleStatusChange}
                disabled={updating}
                size="sm"
                width="150px"
              >
                <Select.HiddenSelect />
                <Select.Control>
                  <Select.Trigger>
                    <Select.ValueText placeholder="Select status" />
                  </Select.Trigger>
                  <Select.IndicatorGroup>
                    <Select.Indicator />
                  </Select.IndicatorGroup>
                </Select.Control>
                <Portal>
                  <Select.Positioner>
                    <Select.Content>
                      {statusCollection.items.map((status) => (
                        <Select.Item item={status} key={status.value}>
                          {status.label}
                          <Select.ItemIndicator />
                        </Select.Item>
                      ))}
                    </Select.Content>
                  </Select.Positioner>
                </Portal>
              </Select.Root>
            </Box>
          </HStack>
        </HStack>

        {/* Product Overview */}
        <Box
          borderWidth={1}
          borderRadius="lg"
          shadow="lg"
          bg="white"
          p={6}
        >
          <Grid templateColumns={{ base: "1fr", md: "300px 1fr" }} gap={6}>
            {/* Product Image */}
            <GridItem>
              <Box w="100%" h="300px">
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
                    <Text color="gray.500">No Image</Text>
                  </Box>
                )}
              </Box>
            </GridItem>

            {/* Product Info */}
            <GridItem>
              <VStack align="start" gap={4}>
                <Heading size="xl" color="gray.700">
                  {product.title}
                </Heading>

                <HStack gap={4}>
                  <Text fontSize="sm" color="gray.600">
                    <strong>Handle:</strong> {product.handle}
                  </Text>
                  <Text fontSize="sm" color="gray.600">
                    <strong>ID:</strong> {product.id}
                  </Text>
                </HStack>

                {product.description && (
                  <Box>
                    <Text fontWeight="semibold" mb={2}>Description:</Text>
                    <Text color="gray.600">{product.description}</Text>
                  </Box>
                )}

                <VStack align="start" gap={2}>
                  <Text fontSize="sm" color="gray.500">
                    Created: {new Date(product.created_at).toLocaleDateString()}
                  </Text>
                  <Text fontSize="sm" color="gray.500">
                    Updated: {new Date(product.updated_at).toLocaleDateString()}
                  </Text>
                </VStack>
              </VStack>
            </GridItem>
          </Grid>
        </Box>

        {/* Variants Table */}
        <Box
          borderWidth={1}
          borderRadius="lg"
          shadow="lg"
          bg="white"
          overflow="hidden"
        >
          <Box p={4} bg="gray.50" borderBottomWidth={1}>
            <Heading size="md" color="gray.700">
              Product Variants ({product.variants?.length || 0})
            </Heading>
          </Box>

          {product.variants && product.variants.length > 0 ? (
            <Box overflowX="auto">
              <Table.Root size="md" variant="outline">
                <Table.Header>
                  <Table.Row>
                    <Table.ColumnHeader>Title</Table.ColumnHeader>
                    <Table.ColumnHeader>SKU</Table.ColumnHeader>
                    <Table.ColumnHeader>Price</Table.ColumnHeader>
                    <Table.ColumnHeader>Inventory</Table.ColumnHeader>
                    <Table.ColumnHeader>Inventory Management</Table.ColumnHeader>
                    <Table.ColumnHeader>Options</Table.ColumnHeader>
                  </Table.Row>
                </Table.Header>
                <Table.Body>
                  {product.variants.map((variant) => {
                    const price = getVariantPrice(variant);
                    return (
                      <Table.Row key={variant.id}>
                        <Table.Cell>
                          <VStack align="start" gap={1}>
                            <Text fontWeight="semibold">{variant.title}</Text>
                            <Text fontSize="xs" color="gray.500" fontFamily="mono">
                              {variant.id}
                            </Text>
                          </VStack>
                        </Table.Cell>

                        <Table.Cell>
                          <Text fontFamily="mono" fontSize="sm">
                            {variant.sku || 'No SKU'}
                          </Text>
                        </Table.Cell>

                        <Table.Cell>
                          {price ? (
                            <VStack gap={0} align="start">
                              <Text fontWeight="bold">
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

                        <Table.Cell>
                          <Badge
                            colorPalette={getInventoryColor(variant.inventory_quantity, variant.manage_inventory)}
                            variant="outline"
                          >
                            {getInventoryText(variant)}
                          </Badge>
                        </Table.Cell>

                        <Table.Cell>
                          <VStack align="start" gap={1}>
                            <Badge
                              colorPalette={variant.manage_inventory ? 'green' : 'gray'}
                              variant="outline"
                              size="sm"
                            >
                              {variant.manage_inventory ? 'Tracked' : 'Not tracked'}
                            </Badge>
                            {variant.allow_backorder && (
                              <Badge colorPalette="blue" variant="outline" size="sm">
                                Backorder allowed
                              </Badge>
                            )}
                          </VStack>
                        </Table.Cell>

                        <Table.Cell>
                          {variant.options && Object.keys(variant.options).length > 0 ? (
                            <VStack align="start" gap={1}>
                              {Object.entries(variant.options).map(([key, value]) => (
                                <Text key={key} fontSize="sm">
                                  <strong>{key}:</strong> {value.value}
                                </Text>
                              ))}
                            </VStack>
                          ) : (
                            <Text fontSize="sm" color="gray.400">
                              No options
                            </Text>
                          )}
                        </Table.Cell>
                      </Table.Row>
                    );
                  })}
                </Table.Body>
              </Table.Root>
            </Box>
          ) : (
            <Flex justify="center" align="center" minH="200px">
              <VStack gap={2}>
                <Text fontSize="lg" color="gray.500">No variants found</Text>
                <Text fontSize="sm" color="gray.400">This product has no variants configured</Text>
              </VStack>
            </Flex>
          )}
        </Box>
      </VStack>
    </Container>
  );
}
