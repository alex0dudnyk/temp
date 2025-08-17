/// <reference types="vite/client" />

declare const __BASE__: string
declare const __BACKEND_URL__: string
declare const __STOREFRONT_URL__: string

interface ImportMetaEnv {
  readonly VITE_BACKEND_URL?: string
  readonly VITE_STOREFRONT_URL?: string
  readonly DEV: boolean
  readonly PROD: boolean
}

interface ImportMeta {
  readonly env: ImportMetaEnv
}