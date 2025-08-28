'use client';

import { useAuth } from '@/context/AuthContext';
import { Button, Link as CLink, Flex } from '@chakra-ui/react';
import NextLink from 'next/link';

export default function NavBar() {
  const { logout } = useAuth();

  return (
    <Flex as="nav" bg="gray.100" p={4} gap={4} align="center">
      <CLink as={NextLink} href="/products">
        Products
      </CLink>
      <CLink as={NextLink} href="/orders">
        Orders
      </CLink>
      <Button ml="auto" size="sm" onClick={logout}>
        Logout
      </Button>
    </Flex>
  );
}
