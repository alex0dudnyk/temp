import Sidebar from "@/components/Sidebar";
import { Box } from "@chakra-ui/react";
import { ReactNode } from "react";
import Providers from "./providers";

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body>
        <Providers>
          <Box display="flex" minH="100vh">
            <Sidebar />
            <Box flex={1} ml="240px" overflow="auto">
              {children}
            </Box>
          </Box>
        </Providers>
      </body>
    </html>
  );
}
