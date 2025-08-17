import { defineConfig } from "vite"
import { resolve } from "path"

export default defineConfig({
  resolve: {
    alias: {
      "@": resolve(__dirname, "./"),
      "src": resolve(__dirname, "../"),
    },
  },
  root: resolve(__dirname, "./"),
  build: {
    outDir: resolve(__dirname, "../../dist/admin"),
  },
  server: {
    fs: {
      allow: ["../../../"],
    },
  },
  plugins: [],
})