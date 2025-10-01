'use client';

import { Container, Heading, VStack } from '@chakra-ui/react';
import { useRouter } from 'next/navigation';

export default function Home() {
  const router = useRouter();


  return (
    <Container maxW="4xl" py={8}>
      <VStack gap={6} align="stretch">
        <Heading size="lg" textAlign="center" color="gray.700">
          Admin Dashboard
        </Heading>
      </VStack>
    </Container>
  );
}
