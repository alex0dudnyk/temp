'use client';

import { system } from '@/lib/chakra-system';
import { ChakraProvider } from '@chakra-ui/react';
import { ReactNode } from 'react';

export default function Providers({ children }: { children: ReactNode }) {
  return (
    <ChakraProvider value={system}>{children}</ChakraProvider>
  );
}
