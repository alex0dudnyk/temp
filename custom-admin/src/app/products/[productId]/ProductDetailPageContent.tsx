'use client';

import {
  getProductWithDetails,
  updateProductMetadata,
  updateVariantMetadata
} from '@/lib/data/products';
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
        const response = await getProductWithDetails(productId);

        if (response.product) {
          setProduct(sortProductVariants(response.product));
        }

        setHiddenProductIds(response.hiddenProductIds);
        setOosProductIds(response.oosProductIds);
        setHiddenVariantIds(response.hiddenVariantIds);
        setOosVariantIds(response.oosVariantIds);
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
      amount: price.amount,
      currency: price.currency_code.toUpperCase()
    };
  };

  // Function to update product metadata via vendor endpoints
  const handleUpdateProductMetadata = async (key: 'OutOfStock' | 'NotVisible', value: boolean) => {
    if (!product || updating) return;

    if (key === 'NotVisible') {
      if (value) {
        setHiddenProductIds((prev) => [...prev, product.id]);
      } else {
        setHiddenProductIds((prev) => prev.filter((id) => id !== product.id));
      }
    } else if (key === 'OutOfStock') {
      if (value) {
        setOosProductIds((prev) => [...prev, product.id]);
      } else {
        setOosProductIds((prev) => prev.filter((id) => id !== product.id));
      }
    }

    setUpdating(true);
    try {
      const result = await updateProductMetadata(product.id, key, value);

      if (!result.success) {
        if (key === 'NotVisible') {
          if (value) {
            setHiddenProductIds((prev) => prev.filter((id) => id !== product.id));
          } else {
            setHiddenProductIds((prev) => [...prev, product.id]);
          }
        } else if (key === 'OutOfStock') {
          if (value) {
            setOosProductIds((prev) => prev.filter((id) => id !== product.id));
          } else {
            setOosProductIds((prev) => [...prev, product.id]);
          }
        }
        setError(result.error || 'Failed to update product metadata');
      }
    } catch (err) {
      if (key === 'NotVisible') {
        if (value) {
          setHiddenProductIds((prev) => prev.filter((id) => id !== product.id));
        } else {
          setHiddenProductIds((prev) => [...prev, product.id]);
        }
      } else if (key === 'OutOfStock') {
        if (value) {
          setOosProductIds((prev) => prev.filter((id) => id !== product.id));
        } else {
          setOosProductIds((prev) => [...prev, product.id]);
        }
      }
      console.error('Error updating product metadata:', err);
      setError(err instanceof Error ? err.message : 'Failed to update product metadata');
    } finally {
      setUpdating(false);
    }
  };

  // Function to update variant metadata via vendor endpoints
  const handleUpdateVariantMetadata = async (variantId: string, key: 'OutOfStock' | 'NotVisible', value: boolean) => {
    if (!product || updating) return;

    if (key === 'NotVisible') {
      if (value) {
        setHiddenVariantIds((prev) => [...prev, variantId]);
      } else {
        setHiddenVariantIds((prev) => prev.filter((id) => id !== variantId));
      }
    } else if (key === 'OutOfStock') {
      if (value) {
        setOosVariantIds((prev) => [...prev, variantId]);
      } else {
        setOosVariantIds((prev) => prev.filter((id) => id !== variantId));
      }
    }

    setUpdating(true);
    try {
      const result = await updateVariantMetadata(variantId, key, value);

      if (!result.success) {
        if (key === 'NotVisible') {
          if (value) {
            setHiddenVariantIds((prev) => prev.filter((id) => id !== variantId));
          } else {
            setHiddenVariantIds((prev) => [...prev, variantId]);
          }
        } else if (key === 'OutOfStock') {
          if (value) {
            setOosVariantIds((prev) => prev.filter((id) => id !== variantId));
          } else {
            setOosVariantIds((prev) => [...prev, variantId]);
          }
        }
        setError(result.error || 'Failed to update variant metadata');
      }
    } catch (err) {
      if (key === 'NotVisible') {
        if (value) {
          setHiddenVariantIds((prev) => prev.filter((id) => id !== variantId));
        } else {
          setHiddenVariantIds((prev) => [...prev, variantId]);
        }
      } else if (key === 'OutOfStock') {
        if (value) {
          setOosVariantIds((prev) => prev.filter((id) => id !== variantId));
        } else {
          setOosVariantIds((prev) => [...prev, variantId]);
        }
      }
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
          <Grid templateColumns={{ base: "1fr", md: "100px 1fr" }} gap={6}>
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
          {product.variants && product.variants.length > 0 ? (
            <Box overflowX="auto">
              <Table.Root size="md" variant="outline">
                <Table.Header>
                  <Table.Row>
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
                          <Text>{variant.title}</Text>
                        </Table.Cell>

                        <Table.Cell>
                          {price ? (
                            <VStack textAlign="end" gap={0} align="start">
                              <Text fontWeight="bold">
                                {price.amount}{' '}{price.currency}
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
                                  handleUpdateVariantMetadata(variant.id, 'OutOfStock', details.checked);
                                }}
                                size="sm"
                              >
                                <Switch.HiddenInput />
                                <Switch.Control />
                              </Switch.Root>
                            </HStack>
                            <HStack justifyContent={"space-between"} width="130px" align="center">
                              <Text fontSize="sm" minW="80px">Not Visible:</Text>
                              <Switch.Root
                                checked={isVariantNonVisible(variant)}
                                onCheckedChange={(details) => {
                                  handleUpdateVariantMetadata(variant.id, 'NotVisible', details.checked);
                                }}
                                size="sm"
                              >
                                <Switch.HiddenInput />
                                <Switch.Control />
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
