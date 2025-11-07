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
  Switch,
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
  const [hiddenProductIds, setHiddenProductIds] = useState<string[]>([]);
  const [oosProductIds, setOosProductIds] = useState<string[]>([]);
  const [hiddenVariantIds, setHiddenVariantIds] = useState<string[]>([]);
  const [oosVariantIds, setOosVariantIds] = useState<string[]>([]);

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
        const response: any = await medusaFetch(`/store/vendor/products/${productId}?fields=*variants,*variants.prices,*variants.options,*variants.metadata,*images,*options,*options.values,+metadata`);
        setProduct(sortProductVariants(response.product as AdminProduct));

        const variantIds: string[] = Array.isArray(response?.product?.variants)
          ? (response.product.variants as any[]).map((v: any) => v.id)
          : [];
        const idsQuery = variantIds.length
          ? `${variantIds.map((id) => `variant_id[]=${encodeURIComponent(id)}`).join('&')}`
          : '';

        const [nonvisibleProducts, oosProducts, nonvisibleVariants, oosVariants, me]: any[] = await Promise.all([
          medusaFetch(`/store/vendor/products/nonvisible?product_id=${productId}`) as Promise<any>,
          medusaFetch(`/store/vendor/products/outofstock?product_id=${productId}`) as Promise<any>,
          medusaFetch(`/store/vendor/variants/nonvisible?${idsQuery}`) as Promise<any>,
          medusaFetch(`/store/vendor/variants/outofstock?${idsQuery}`) as Promise<any>,
        ]);
        setHiddenProductIds(nonvisibleProducts?.non_visible_product_ids || []);
        setOosProductIds(oosProducts?.oos_product_ids || []);
        setHiddenVariantIds(nonvisibleVariants?.non_visible_variant_ids || []);
        setOosVariantIds(oosVariants?.oos_variant_ids || []);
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

  // Function to update product metadata via vendor endpoints
  const updateProductMetadata = async (key: 'OutOfStock' | 'NotVisible', value: boolean) => {
    if (!product || updating) return;

    setUpdating(true);
    try {
      if (key === 'NotVisible') {
        await medusaFetch(`/store/vendor/products/${product.id}/nonvisible`, { method: 'POST', body: { value } as any } as any);
        if (value) {
          setHiddenProductIds((prev) => [...prev, product.id]);
        } else {
          setHiddenProductIds((prev) => prev.filter((id) => id !== product.id));
        }
      }
      if (key === 'OutOfStock') {
        await medusaFetch(`/store/vendor/products/${product.id}/outofstock`, { method: 'POST', body: { value } as any } as any);
        if (value) {
          setOosProductIds((prev) => [...prev, product.id]);
        } else {
          setOosProductIds((prev) => prev.filter((id) => id !== product.id));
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
        await medusaFetch(`/store/vendor/variants/${variantId}/nonvisible`, { method: 'POST', body: { value } as any } as any);
        if (value) {
          setHiddenVariantIds((prev) => [...prev, variantId]);
        } else {
          setHiddenVariantIds((prev) => prev.filter((id) => id !== variantId));
        }
      }
      if (key === 'OutOfStock') {
        await medusaFetch(`/store/vendor/variants/${variantId}/outofstock`, { method: 'POST', body: { value } as any } as any);
        if (value) {
          setOosVariantIds((prev) => [...prev, variantId]);
        } else {
          setOosVariantIds((prev) => prev.filter((id) => id !== variantId));
        }
      }

    } catch (err) {
      console.error('Error updating variant metadata:', err);
      setError(err instanceof Error ? err.message : 'Failed to update variant metadata');
    } finally {
      setUpdating(false);
    }
  };

  const isProductNonVisible = (product: AdminProduct) => {
    return hiddenProductIds.includes(product.id);
  };
  const isProductOutOfStock = (product: AdminProduct) => {
    return oosProductIds.includes(product.id);
  };
  const isVariantNonVisible = (variant: AdminProductVariant) => {
    return hiddenVariantIds.includes(variant.id);
  };
  const isVariantOutOfStock = (variant: AdminProductVariant) => {
    console.log('oosVariantIds', oosVariantIds);
    return oosVariantIds.includes(variant.id);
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
              <Box w="100px" h="100px">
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

                {product.description && (
                  <Box>
                    <Text fontWeight="semibold" mb={2}>Description:</Text>
                    <Text color="gray.600">{product.description}</Text>
                  </Box>
                )}

                <VStack align="start" gap={2}>
                  <Text fontSize="sm" color="gray.500">
                    Created: {product.created_at ? new Date(product.created_at).toLocaleDateString('uk-UA') : 'N/A'}
                  </Text>
                  <Text fontSize="sm" color="gray.500">
                    Updated: {product.updated_at ? new Date(product.updated_at).toLocaleDateString('uk-UA') : 'N/A'}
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
                    <Table.ColumnHeader>Product</Table.ColumnHeader>
                    <Table.ColumnHeader>Variant</Table.ColumnHeader>
                    <Table.ColumnHeader>Price</Table.ColumnHeader>
                    <Table.ColumnHeader>Controls</Table.ColumnHeader>
                  </Table.Row>
                </Table.Header>
                <Table.Body>
                  {product.variants.map((variant) => {
                    const price = getVariantPrice(variant);
                    return (
                      <Table.Row key={variant.id}>
                        <Table.Cell>
                          <Text fontWeight="semibold">{product.title}</Text>
                        </Table.Cell>

                        <Table.Cell>
                          <Text>{variant.title}</Text>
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
                          <VStack align="start" gap={2}>
                            <HStack justifyContent={"space-between"} width="130px" align="center">
                              <Text fontSize="sm" minW="80px">Out of Stock:</Text>
                              <Switch.Root
                                checked={isVariantOutOfStock(variant)}
                                onCheckedChange={(details) => {
                                  console.log('Switch changed:', details);
                                  updateVariantMetadata(variant.id, 'OutOfStock', details.checked);
                                }}
                                disabled={updating}
                                size="sm"
                              >
                                <Switch.HiddenInput />
                                <Switch.Control>
                                  <Switch.Thumb />
                                </Switch.Control>
                              </Switch.Root>
                            </HStack>
                            <HStack justifyContent={"space-between"} width="130px" align="center">
                              <Text fontSize="sm" minW="80px">Not Visible:</Text>
                              <Switch.Root
                                checked={isVariantNonVisible(variant)}
                                onCheckedChange={(details) => {
                                  console.log('Switch changed:', details);
                                  updateVariantMetadata(variant.id, 'NotVisible', details.checked);
                                }}
                                disabled={updating}
                                size="sm"
                              >
                                <Switch.HiddenInput />
                                <Switch.Control>
                                  <Switch.Thumb />
                                </Switch.Control>
                              </Switch.Root>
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
