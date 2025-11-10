'use client';
import { logoutAction } from '@/lib/data/customer';
import { Box, Button, HStack, Text, VStack } from '@chakra-ui/react';
import { usePathname, useRouter } from 'next/navigation';
import { useState } from 'react';

interface SidebarItem {
  label: string;
  path: string;
  icon?: string;
}

const sidebarItems: SidebarItem[] = [
  // {
  //   label: 'Dashboard',
  //   path: '/',
  //   icon: '🏠'
  // },
  {
    label: 'Products',
    path: '/products',
    icon: '📦'
  },
  {
    label: 'Orders',
    path: '/orders',
    icon: '📋'
  },
  {
    label: 'Social Media Links',
    path: '/social-media-links',
    icon: '💬'
  }
];

export default function Sidebar() {
  const router = useRouter();
  const pathname = usePathname();
  const [isLoggingOut, setIsLoggingOut] = useState(false);

  // Check if current path matches or starts with item path
  const isActive = (itemPath: string) => {
    return pathname === itemPath || pathname.startsWith(itemPath);
  };

  const handleLogout = async () => {
    try {
      setIsLoggingOut(true);
      await logoutAction();
    } catch (error) {
      console.error('Logout error:', error);
      setIsLoggingOut(false);
    }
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
      display="flex"
      flexDirection="column"
    >
      <VStack align="stretch" gap={1} flex="1">
        {/* Logo/Header */}
        <Box mb={6}>
          <Text fontSize="xl" fontWeight="bold" color="gray.700" textAlign="center">
            Admin Panel
          </Text>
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

      {/* Logout Button */}
      <Box pt={4}>
        <Button
          width="100%"
          variant="ghost"
          onClick={handleLogout}
          loading={isLoggingOut}
        >
          Logout
        </Button>
      </Box>
    </Box>
  );
}
