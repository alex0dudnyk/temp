import { z } from "zod"

interface IGamingProductInfo_Props {
    priceForMinQuantity: number,
    minQuantity: number,
    maxPacks: number
}

export const gamingProductInfo_Schema = ({priceForMinQuantity, minQuantity, maxPacks}:IGamingProductInfo_Props) =>
    z.object({
        price: z
            .number({ invalid_type_error: "Please enter an amount" })
            .min(priceForMinQuantity, `The minimum price is — ${priceForMinQuantity} $`)
            .max(priceForMinQuantity * maxPacks, `The maximum is ${priceForMinQuantity * maxPacks}`),

        coins: z
            .number({ invalid_type_error: "Please enter the number of coins" })
            .min(minQuantity, `Minimum ${minQuantity} coins`)
            .max(minQuantity * maxPacks, `Maximum ${minQuantity * maxPacks} coins`),

        packs: z
            .number({ invalid_type_error: "Please enter the number of packs" })
            .min(1, "Minimum 1 pack")
            .max(maxPacks, `Maximum ${maxPacks} packs`),
    })


export type GamingProductInfo_FormSchema = ReturnType<typeof gamingProductInfo_Schema>
