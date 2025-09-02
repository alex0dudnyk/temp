'use client';

import Sidebar from "@/components/Sidebar";
import { Box } from "@chakra-ui/react";
import { usePathname } from "next/navigation";
import { ReactNode } from "react";
import Providers from "./providers";

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body>
        <Providers>
          <LayoutContent>{children}</LayoutContent>
        </Providers>
      </body>
    </html>
  );
}

function LayoutContent({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  const isLoginPage = pathname === '/login';

  if (isLoginPage) {
    return <Box minH="100vh">{children}</Box>;
  }

  return (
    <Box display="flex" minH="100vh">
      <Sidebar />
      <Box flex={1} ml="240px" overflow="auto">
        {children}
      </Box>
    </Box>
  );
}
