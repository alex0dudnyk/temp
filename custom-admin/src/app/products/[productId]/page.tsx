'use client';

import { medusaFetch } from '@/lib/medusa-client';
import {
  Box,
  Button,
  Container,
  Flex,
  Grid,
  GridItem,
  HStack,
  Heading,
  Image,
  Spinner,
  Table,
  Text,
  VStack
} from '@chakra-ui/react';


import { useParams, useRouter } from 'next/navigation';
import { useEffect, useState } from 'react';

import { AdminProduct, AdminProductVariant } from '@medusajs/types';

export default function ProductDetailPage() {
  const router = useRouter();
  const params = useParams();
  const productId = params?.productId as string;

  const [product, setProduct] = useState<AdminProduct | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [updating, setUpdating] = useState(false);
  const [selectedStatus, setSelectedStatus] = useState<string[]>([]);
  const [currentSalesChannelId, setCurrentSalesChannelId] = useState<string | null>(null);
  const [hiddenProductIds, setHiddenProductIds] = useState<Set<string>>(new Set());
  const [oosProductIds, setOosProductIds] = useState<Set<string>>(new Set());
  const [hiddenVariantIds, setHiddenVariantIds] = useState<Set<string>>(new Set());
  const [oosVariantIds, setOosVariantIds] = useState<Set<string>>(new Set());

  // Helper function to sort product variants by created_at
  const sortProductVariants = (product: AdminProduct): AdminProduct => {
    return {
      ...product,
      variants: product.variants?.sort((a, b) =>
        new Date(a.created_at).getTime() - new Date(b.created_at).getTime()
      )
    };
  };

  useEffect(() => {
    if (!productId) return;

    async function fetchProduct() {
      try {
        const response: any = await medusaFetch(`/store/custom-admin/products/${productId}?fields=*variants,*variants.prices,*variants.options,*variants.metadata,*images,*options,*options.values,+metadata`);
        setProduct(sortProductVariants(response.product as AdminProduct));

        const [hiddenProducts, oosProducts, hiddenVariants, oosVariants, me]: any[] = await Promise.all([
          medusaFetch('/store/vendor/visibility/products') as Promise<any>,
          medusaFetch('/store/vendor/stock/products') as Promise<any>,
          medusaFetch('/store/vendor/visibility/variants') as Promise<any>,
          medusaFetch('/store/vendor/stock/variants') as Promise<any>,
          medusaFetch('/store/vendor') as Promise<any>,
        ]);
        setHiddenProductIds(new Set(((hiddenProducts && hiddenProducts.hidden_product_ids) || []) as string[]));
        setOosProductIds(new Set(((oosProducts && oosProducts.oos_product_ids) || []) as string[]));
        setHiddenVariantIds(new Set(((hiddenVariants && hiddenVariants.hidden_variant_ids) || []) as string[]));
        setOosVariantIds(new Set(((oosVariants && oosVariants.oos_variant_ids) || []) as string[]));
        setCurrentSalesChannelId(Array.isArray(me?.sales_channel_ids) && me.sales_channel_ids.length ? me.sales_channel_ids[0] : null);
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
  // Function to update product metadata via vendor endpoints
  const updateProductMetadata = async (key: 'OutOfStock' | 'NotVisible', value: boolean) => {
    if (!product || updating) return;

    setUpdating(true);
    try {
      if (key === 'NotVisible') {
        if (value) {
          await medusaFetch('/store/vendor/visibility/products/hide', { method: 'POST', body: { ids: [product.id] } as any } as any);
          setHiddenProductIds((prev) => new Set(prev).add(product.id));
        } else {
          await medusaFetch('/store/vendor/visibility/products/show', { method: 'POST', body: { ids: [product.id] } as any } as any);
          setHiddenProductIds((prev) => { const s = new Set(prev); s.delete(product.id); return s; });
        }
      }
      if (key === 'OutOfStock') {
        if (value) {
          await medusaFetch('/store/vendor/stock/products/mark-oos', { method: 'POST', body: { ids: [product.id] } as any } as any);
          setOosProductIds((prev) => new Set(prev).add(product.id));
        } else {
          await medusaFetch('/store/vendor/stock/products/mark-in-stock', { method: 'POST', body: { ids: [product.id] } as any } as any);
          setOosProductIds((prev) => { const s = new Set(prev); s.delete(product.id); return s; });
        }
      }
    } catch (err) {
      console.error('Error updating product metadata:', err);
      setError(err instanceof Error ? err.message : 'Failed to update product metadata');
    } finally {
      setUpdating(false);
    }
  };

  // Function to update variant metadata via vendor endpoints
  const updateVariantMetadata = async (variantId: string, key: 'OutOfStock' | 'NotVisible', value: boolean) => {
    if (!product || updating) return;

    setUpdating(true);
    try {
      if (key === 'NotVisible') {
        if (value) {
          await medusaFetch('/store/vendor/visibility/variants/hide', { method: 'POST', body: { ids: [variantId] } as any } as any);
          setHiddenVariantIds((prev) => new Set(prev).add(variantId));
        } else {
          await medusaFetch('/store/vendor/visibility/variants/show', { method: 'POST', body: { ids: [variantId] } as any } as any);
          setHiddenVariantIds((prev) => { const s = new Set(prev); s.delete(variantId); return s; });
        }
      }
      if (key === 'OutOfStock') {
        if (value) {
          await medusaFetch('/store/vendor/stock/variants/mark-oos', { method: 'POST', body: { ids: [variantId] } as any } as any);
          setOosVariantIds((prev) => new Set(prev).add(variantId));
        } else {
          await medusaFetch('/store/vendor/stock/variants/mark-in-stock', { method: 'POST', body: { ids: [variantId] } as any } as any);
          setOosVariantIds((prev) => { const s = new Set(prev); s.delete(variantId); return s; });
        }
      }

    } catch (err) {
      console.error('Error updating variant metadata:', err);
      setError(err instanceof Error ? err.message : 'Failed to update variant metadata');
    } finally {
      setUpdating(false);
    }
  };

  // Helper functions to check metadata state
  const isProductMetadataActive = (key: 'OutOfStock' | 'NotVisible'): boolean => {
    if (!product) return false;
    if (key === 'NotVisible') return hiddenProductIds.has(product.id);
    if (key === 'OutOfStock') return oosProductIds.has(product.id);
    return false;
  };

  const isVariantMetadataActive = (variant: AdminProductVariant, key: 'OutOfStock' | 'NotVisible'): boolean => {
    if (key === 'NotVisible') return hiddenVariantIds.has(variant.id);
    if (key === 'OutOfStock') return oosVariantIds.has(variant.id);
    return false;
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

                {/* Product Metadata Controls */}
                <Box w="100%">
                  <Text fontWeight="semibold" mb={3}>Product Controls</Text>
                  <VStack align="start" gap={3} bg="gray.50" p={4} borderRadius="md">
                    <HStack gap={4} w="100%">
                      <input
                        type="checkbox"
                        checked={isProductMetadataActive('OutOfStock')}
                        onChange={(e) => updateProductMetadata('OutOfStock', e.target.checked)}
                        disabled={updating}
                      />
                      <VStack align="start" gap={0}>
                        <Text fontSize="sm" fontWeight="medium">Out of Stock</Text>
                        <Text fontSize="xs" color="gray.500">
                          Mark this product as out of stock for current vendor channel
                        </Text>
                      </VStack>
                    </HStack>

                    <HStack gap={4} w="100%">
                      <input
                        type="checkbox"
                        checked={isProductMetadataActive('NotVisible')}
                        onChange={(e) => updateProductMetadata('NotVisible', e.target.checked)}
                        disabled={updating}
                      />
                      <VStack align="start" gap={0}>
                        <Text fontSize="sm" fontWeight="medium">Not Visible</Text>
                        <Text fontSize="xs" color="gray.500">
                          Hide this product from current vendor channel
                        </Text>
                      </VStack>
                    </HStack>

                    {currentSalesChannelId && (
                      <Text fontSize="xs" color="gray.400">
                        Current Sales Channel: {currentSalesChannelId}
                      </Text>
                    )}
                  </VStack>
                </Box>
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
                    <Table.ColumnHeader>Options</Table.ColumnHeader>
                    <Table.ColumnHeader>Controls</Table.ColumnHeader>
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
                          {variant.options && Object.keys(variant.options).length > 0 ? (
                            <VStack align="start" gap={1}>
                              {Object.entries(variant.options).map(([key, value]) => (
                                <Text key={key} fontSize="sm">
                                  <strong>{key}:</strong> {typeof value === 'object' && value && 'value' in value ? String((value as any).value) : String(value)}
                                </Text>
                              ))}
                            </VStack>
                          ) : (
                            <Text fontSize="sm" color="gray.400">
                              No options
                            </Text>
                          )}
                        </Table.Cell>

                        <Table.Cell>
                          <VStack align="start" gap={2}>
                            <HStack gap={2}>
                              <input
                                type="checkbox"
                                checked={isVariantMetadataActive(variant, 'OutOfStock')}
                                onChange={(e) => updateVariantMetadata(variant.id, 'OutOfStock', e.target.checked)}
                                disabled={updating}
                              />
                              <Text fontSize="xs">Out of Stock</Text>
                            </HStack>
                            <HStack gap={2}>
                              <input
                                type="checkbox"
                                checked={isVariantMetadataActive(variant, 'NotVisible')}
                                onChange={(e) => updateVariantMetadata(variant.id, 'NotVisible', e.target.checked)}
                                disabled={updating}
                              />
                              <Text fontSize="xs">Not Visible</Text>
                            </HStack>
                          </VStack>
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
