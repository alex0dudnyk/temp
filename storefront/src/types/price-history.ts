export type VariantPriceHistory = {
  id: string
  variant_id: string
  raw_amount: {
    value: number
    precision: number
  }
  created_at: string
  updated_at: string
  deleted_at: string
  amount: number
}
