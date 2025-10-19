import { z } from "zod"

interface IGamingProductInfo_Props {
  priceForMinQuantity: number
  minQuantity: number
  maxPacks: number
}
export const gamingProductInfo_Schema = ({
  priceForMinQuantity,
  minQuantity,
  maxPacks,
}: IGamingProductInfo_Props) =>
  z.object({
    price: z.coerce
      .number({ invalid_type_error: "Please enter an amount" })
      .min(
        priceForMinQuantity,
        `The minimum price is — ${priceForMinQuantity} $`
      )
      .max(
        priceForMinQuantity * maxPacks,
        `The maximum is ${priceForMinQuantity * maxPacks} $`
      ),

    coins: z.coerce
      .number({ invalid_type_error: "Please enter the number of coins" })
      .min(1, `Minimum ${minQuantity} coins`)
      .max(maxPacks, `Maximum ${minQuantity * maxPacks} coins`),

    packs: z.coerce
      .number({ invalid_type_error: "Please enter the number of packs" })
      .min(1, "Minimum 1 pack")
      .max(maxPacks, `Maximum ${maxPacks} packs`),
  })

export type GamingProductInfo_FormSchema = z.infer<
  ReturnType<typeof gamingProductInfo_Schema>
>
