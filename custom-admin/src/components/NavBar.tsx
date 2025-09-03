'use client';

import { Link as CLink, Flex } from '@chakra-ui/react';
import NextLink from 'next/link';

export default function NavBar() {
  return (
    <Flex as="nav" bg="gray.100" p={4} gap={4} align="center">
      <CLink as={NextLink} href="/products">
        Products
      </CLink>
      <CLink as={NextLink} href="/orders">
        Orders
      </CLink>
    </Flex>
  );
}
