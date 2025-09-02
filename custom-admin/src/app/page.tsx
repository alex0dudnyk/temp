'use client';

import { useSalesChannel } from '@/hooks/use-sales-channel';
import { Box, Card, Container, Flex, Heading, Spinner, Text, VStack } from '@chakra-ui/react';
import { useRouter } from 'next/navigation';
import { useEffect } from 'react';

export default function Home() {
  const { currentUser, salesChannelId, loading, error } = useSalesChannel();
  const router = useRouter();

  useEffect(() => {
    if (!loading && !currentUser && !error) {
      router.push('/login');
    }
  }, [currentUser, loading, error, router]);

  if (loading) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Spinner size="lg" />
          <Text>Loading user information...</Text>
        </VStack>
      </Flex>
    );
  }

  if (error) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text color="red.500" fontSize="lg">Error loading user data</Text>
          <Text color="gray.600">{error}</Text>
        </VStack>
      </Flex>
    );
  }

  if (!currentUser) {
    return null;
  }

  return (
    <Container maxW="4xl" py={8}>
      <VStack gap={6} align="stretch">
        <Heading size="lg" textAlign="center" color="gray.700">
          Admin Dashboard
        </Heading>

        <Card.Root>
          <Card.Header>
            <Card.Title>User Information</Card.Title>
          </Card.Header>
          <Card.Body>
            <VStack gap={4} align="stretch">
              <Box>
                <Text fontWeight="semibold" fontSize="sm" color="gray.600">
                  User ID:
                </Text>
                <Text fontFamily="mono" fontSize="sm">
                  {currentUser.id}
                </Text>
              </Box>

              <Box>
                <Text fontWeight="semibold" fontSize="sm" color="gray.600">
                  Email:
                </Text>
                <Text fontSize="sm">
                  {currentUser.email}
                </Text>
              </Box>

              {(currentUser.first_name || currentUser.last_name) && (
                <Box>
                  <Text fontWeight="semibold" fontSize="sm" color="gray.600">
                    Name:
                  </Text>
                  <Text fontSize="sm">
                    {currentUser.first_name} {currentUser.last_name}
                  </Text>
                </Box>
              )}
            </VStack>
          </Card.Body>
        </Card.Root>
      </VStack>
    </Container>
  );
}
