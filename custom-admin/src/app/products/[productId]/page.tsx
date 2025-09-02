'use client';

import { medusa } from '@/lib/medusa-client';
import { salesChannelStore } from '@/lib/sales-channel-store';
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
        // Get current sales channel
        const salesChannelId = await salesChannelStore.getCurrentUserSalesChannelId();
        setCurrentSalesChannelId(salesChannelId);

        const response = await medusa.admin.product.retrieve(productId, {
          fields: '*variants,*variants.prices,*variants.options,*variants.metadata,*images,*options,*options.values,+metadata'
        });

        // Sort variants by created_at before setting the product
        setProduct(sortProductVariants(response.product));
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
  // Function to update product metadata
  const updateProductMetadata = async (key: 'OutOfStock' | 'NotVisible', value: boolean) => {
    if (!product || !currentSalesChannelId || updating) return;

    setUpdating(true);
    try {
      const existingMetadata = product.metadata || {};
      let updatedMetadata = { ...existingMetadata };

      if (value) {
        // Add or update metadata for current sales channel
        const existingKeyData = updatedMetadata[key];
        updatedMetadata[key] = {
          ...(typeof existingKeyData === 'object' && existingKeyData !== null ? existingKeyData : {}),
          [currentSalesChannelId]: true
        };
      } else {
        // Remove metadata for current sales channel
        const existingKeyData = updatedMetadata[key];
        if (existingKeyData && typeof existingKeyData === 'object' && existingKeyData !== null) {
          const keyMetadata = { ...existingKeyData };
          delete keyMetadata[currentSalesChannelId];

          // Keep the key even if empty
          updatedMetadata[key] = keyMetadata;
        }
      }

      const response = await medusa.admin.product.update(product.id, {
        metadata: updatedMetadata
      });

      // Update local state with the new product data
      setProduct(sortProductVariants(response.product));
      console.log(`Product metadata ${key} updated for sales channel ${currentSalesChannelId}`);

    } catch (err) {
      console.error('Error updating product metadata:', err);
      setError(err instanceof Error ? err.message : 'Failed to update product metadata');
    } finally {
      setUpdating(false);
    }
  };

  // Function to update variant metadata
  const updateVariantMetadata = async (variantId: string, key: 'OutOfStock' | 'NotVisible', value: boolean) => {
    if (!product || !currentSalesChannelId || updating) return;

    setUpdating(true);
    try {
      const variant = product.variants?.find(v => v.id === variantId);
      if (!variant) return;

      const existingMetadata = variant.metadata || {};
      let updatedMetadata = { ...existingMetadata };

      if (value) {
        // Add or update metadata for current sales channel
        const existingKeyData = updatedMetadata[key];
        updatedMetadata[key] = {
          ...(typeof existingKeyData === 'object' && existingKeyData !== null ? existingKeyData : {}),
          [currentSalesChannelId]: true
        };
            } else {
        // Remove metadata for current sales channel
        const existingKeyData = updatedMetadata[key];
        if (existingKeyData && typeof existingKeyData === 'object' && existingKeyData !== null) {
          const keyMetadata = { ...existingKeyData };
          delete keyMetadata[currentSalesChannelId];

          // Keep the key even if empty
          updatedMetadata[key] = keyMetadata;
        }
      }

      // Try to update variant using direct variant update
      try {
        // First try medusa.admin.productVariant.update
        if ('productVariant' in medusa.admin && medusa.admin.productVariant && typeof medusa.admin.productVariant === 'object' && 'update' in medusa.admin.productVariant) {
          await (medusa.admin.productVariant as any).update(variantId, {
            metadata: updatedMetadata
          });
          console.log(`Variant metadata ${key} updated for sales channel ${currentSalesChannelId} using direct variant update`);

          // Refetch product to get updated data
          const response = await medusa.admin.product.retrieve(product.id, {
            fields: '*variants,*variants.prices,*variants.options,*variants.metadata,*images,*options,*options.values,+metadata'
          });
          setProduct(sortProductVariants(response.product));
        } else {
          throw new Error('Direct variant update not available');
        }
      } catch (directUpdateError) {
        console.warn('Direct variant update failed, trying alternative approach:', directUpdateError);

        // Fallback: update via product update with all variants
        const updatedVariants = product.variants?.map(v =>
          v.id === variantId ? { id: v.id, metadata: updatedMetadata } : { id: v.id, metadata: v.metadata }
        );

        if (updatedVariants) {
          await medusa.admin.product.update(product.id, {
            variants: updatedVariants
          });
          console.log(`Variant metadata ${key} updated for sales channel ${currentSalesChannelId} using product update`);

          // Refetch product to get updated data
          const response = await medusa.admin.product.retrieve(product.id, {
            fields: '*variants,*variants.prices,*variants.options,*variants.metadata,*images,*options,*options.values,+metadata'
          });
          setProduct(sortProductVariants(response.product));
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
    if (!product?.metadata || !currentSalesChannelId) return false;
    const keyData = product.metadata[key];
    if (!keyData || typeof keyData !== 'object' || keyData === null) return false;
    return Boolean(keyData[currentSalesChannelId]);
  };

  const isVariantMetadataActive = (variant: AdminProductVariant, key: 'OutOfStock' | 'NotVisible'): boolean => {
    if (!variant.metadata || !currentSalesChannelId) return false;
    const keyData = variant.metadata[key];
    if (!keyData || typeof keyData !== 'object' || keyData === null) return false;
    return Boolean(keyData[currentSalesChannelId]);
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
                {currentSalesChannelId && (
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
                            Mark this product as out of stock for current sales channel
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
                            Hide this product from current sales channel
                          </Text>
                        </VStack>
                      </HStack>

                      <Text fontSize="xs" color="gray.400">
                        Current Sales Channel: {currentSalesChannelId}
                      </Text>
                    </VStack>
                  </Box>
                )}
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
                    {currentSalesChannelId && (
                      <Table.ColumnHeader>Controls</Table.ColumnHeader>
                    )}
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
                                  <strong>{key}:</strong> {typeof value === 'object' && value && 'value' in value ? String(value.value) : String(value)}
                                </Text>
                              ))}
                            </VStack>
                          ) : (
                            <Text fontSize="sm" color="gray.400">
                              No options
                            </Text>
                          )}
                        </Table.Cell>

                        {currentSalesChannelId && (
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
                        )}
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
