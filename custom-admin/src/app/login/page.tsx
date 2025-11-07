'use client';

import { loginAction } from '@/lib/data/customer';
import { Box, Button, Flex, Heading, Input, Stack, Text } from '@chakra-ui/react';
import { useRouter } from 'next/navigation';
import { useEffect } from 'react';
import { useFormState } from 'react-dom';

export default function LoginPage() {
  const router = useRouter();
  const [state, formAction, isPending] = useFormState(loginAction, null);

  useEffect(() => {
    if (state?.success) {
      router.push('/');
      router.refresh();
    }
  }, [state, router]);

  return (
    <Flex minH="100vh" align="center" justify="center" bg="gray.50">
      <Box
        bg="white"
        p={8}
        borderRadius="lg"
        shadow="lg"
        width="sm"
      >
        <form action={formAction}>
          <Stack gap={4}>
            <Heading size="lg" textAlign="center" color="gray.700">
              Vendor Admin
        </Heading>
            <Text textAlign="center" color="gray.600" fontSize="sm">
              Sign in to manage your store
            </Text>

            {state?.error && (
              <Box
                bg="red.50"
                borderWidth={1}
                borderColor="red.200"
                borderRadius="md"
                p={3}
              >
                <Text color="red.800" fontSize="sm">
                  {state.error}
                </Text>
              </Box>
            )}

        <Input
              name="email"
          placeholder="Email"
          type="email"
              size="lg"
              required
        />
        <Input
              name="password"
          placeholder="Password"
          type="password"
              size="lg"
              required
        />
            <Button
              type="submit"
              loading={isPending}
              colorPalette="blue"
              size="lg"
              width="100%"
            >
              Sign In
        </Button>
      </Stack>
        </form>
      </Box>
    </Flex>
  );
}
