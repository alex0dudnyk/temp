'use client';

import { useSalesChannel } from '@/hooks/use-sales-channel';
import { Badge, Box, HStack, Text, VStack } from '@chakra-ui/react';
import { usePathname, useRouter } from 'next/navigation';

interface SidebarItem {
  label: string;
  path: string;
  icon?: string;
}

const sidebarItems: SidebarItem[] = [
  {
    label: 'Dashboard',
    path: '/',
    icon: '🏠'
  },
  {
    label: 'Products',
    path: '/products',
    icon: '📦'
  },
  {
    label: 'Orders',
    path: '/orders',
    icon: '📋'
  }
];

export default function Sidebar() {
  const router = useRouter();
  const pathname = usePathname();
  const { currentUser, salesChannelId } = useSalesChannel();

  // Check if current path matches or starts with item path
  const isActive = (itemPath: string) => {
    return pathname === itemPath || pathname.startsWith(itemPath);
  };

  return (
    <Box
      w="240px"
      h="100vh"
      bg="gray.50"
      borderRightWidth={1}
      borderColor="gray.200"
      position="fixed"
      left={0}
      top={0}
      p={4}
    >
      <VStack align="stretch" gap={1}>
        {/* Logo/Header */}
        <Box mb={6}>
          <Text fontSize="xl" fontWeight="bold" color="gray.700" textAlign="center">
            Admin Panel
          </Text>
          {/* Sales Channel Info */}
          {salesChannelId && (
            <Box mt={3} p={2} bg="blue.50" borderRadius="md">
              <Text fontSize="xs" color="gray.600" textAlign="center" mb={1}>
                Sales Channel:
              </Text>
              <Badge colorPalette="blue" variant="solid" size="sm">
                {salesChannelId}
              </Badge>
            </Box>
          )}
          {currentUser && (
            <Box mt={2} p={2} bg="gray.100" borderRadius="md">
              <Text fontSize="xs" color="gray.600" textAlign="center" mb={1}>
                User:
              </Text>
              <Text fontSize="xs" fontFamily="mono" textAlign="center">
                {currentUser.email}
              </Text>
            </Box>
          )}
        </Box>

        {/* Navigation Items */}
        {sidebarItems.map((item) => (
          <Box
            key={item.path}
            px={3}
            py={2}
            borderRadius="md"
            cursor="pointer"
            bg={isActive(item.path) ? 'blue.100' : 'transparent'}
            color={isActive(item.path) ? 'blue.700' : 'gray.600'}
            _hover={{
              bg: isActive(item.path) ? 'blue.100' : 'gray.100',
              color: isActive(item.path) ? 'blue.700' : 'gray.800'
            }}
            transition="all 0.2s"
            onClick={() => router.push(item.path)}
          >
            <HStack gap={3}>
              <Text fontSize="lg">{item.icon}</Text>
              <Text fontWeight={isActive(item.path) ? 'semibold' : 'normal'}>
                {item.label}
              </Text>
            </HStack>
          </Box>
        ))}
      </VStack>
    </Box>
  );
}
