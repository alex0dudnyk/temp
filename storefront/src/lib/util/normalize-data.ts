interface INormalizeCoinsProps {
  userCoins: number
  maxStock: number
  coinsInPack: number
  pricePerPack: number
}

interface INormalizeResponse {
  correctCoins: number
  correctPrice: number
}

export const normalizeCoins = ({
  userCoins,
  maxStock,
  coinsInPack,
  pricePerPack,
}: INormalizeCoinsProps): INormalizeResponse => {
  let correctCoins = Math.min(userCoins, maxStock)

  if (correctCoins % coinsInPack !== 0) {
    const packs = Math.floor(correctCoins / coinsInPack)
    correctCoins = packs * coinsInPack
  }
  correctCoins = Math.max(correctCoins, coinsInPack)

  const correctPrice = (correctCoins / coinsInPack) * pricePerPack

  return { correctCoins, correctPrice }
}

interface INormalizePriceProps {
  userPrice: number
  maxStock: number
  coinsInPack: number
  pricePerPack: number
}

export const normalizePrice = ({
  userPrice,
  maxStock,
  coinsInPack,
  pricePerPack,
}: INormalizePriceProps): INormalizeResponse => {
  const maxPacks = maxStock / coinsInPack
  const maxPrice = maxPacks * pricePerPack

  let correctPrice = Math.min(userPrice, maxPrice)
  correctPrice = Math.max(correctPrice, pricePerPack)

  // round packs
  let packs = correctPrice / pricePerPack
  if (!Number.isInteger(packs)) {
    // round down to nearest pack price
    packs = Math.floor(packs)
    correctPrice = packs * pricePerPack
  }

  const correctCoins = packs * coinsInPack

  return { correctCoins, correctPrice }
}
