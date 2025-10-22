type ConvertToLocaleParams = {
  amount: number
  currency_code: string
  minimumFractionDigits?: number
  maximumFractionDigits?: number
  locale?: string
}

export const convertToLocale = ({
  amount,
  currency_code,
  minimumFractionDigits,
  maximumFractionDigits,
  locale = "en-US",
}: ConvertToLocaleParams) => {
  const upperCaseCurrencyCode = currency_code?.toUpperCase()
  try {
    return new Intl.NumberFormat(locale, {
      style: "currency",
      currency: upperCaseCurrencyCode,
      minimumFractionDigits,
      maximumFractionDigits,
    }).format(amount)
  } catch (error) {
    const formattedAmount = new Intl.NumberFormat(locale, {
      minimumFractionDigits,
      maximumFractionDigits,
    }).format(amount)

    return `${formattedAmount} ${upperCaseCurrencyCode}`
  }
}

type ConvertToLocaleResult = {
  amountFormatted: string
  currencySymbol: string
  combined: string // якщо все ж потрібно як рядок
}

export const convertToLocaleCurrent = ({
  amount,
  currency_code,
  minimumFractionDigits,
  maximumFractionDigits,
  locale = "en-US",
}: ConvertToLocaleParams): ConvertToLocaleResult => {
  const upperCaseCurrencyCode = currency_code?.toUpperCase()

  try {
    const formatter = new Intl.NumberFormat(locale, {
      style: "currency",
      currency: upperCaseCurrencyCode,
      minimumFractionDigits,
      maximumFractionDigits,
    })

    const parts = formatter.formatToParts(amount)
    const amountPart = parts.find(
      (p) =>
        p.type === "integer" || p.type === "decimal" || p.type === "fraction"
    )
    const symbolPart = parts.find((p) => p.type === "currency")

    const amountFormatted = parts
      .filter((p) => p.type !== "currency")
      .map((p) => p.value)
      .join("")
      .trim()

    const currencySymbol = symbolPart?.value ?? upperCaseCurrencyCode

    return {
      amountFormatted,
      currencySymbol,
      combined: `${amountFormatted} ${currencySymbol}`,
    }
  } catch {
    const amountFormatted = new Intl.NumberFormat(locale, {
      minimumFractionDigits,
      maximumFractionDigits,
    }).format(amount)

    return {
      amountFormatted,
      currencySymbol: upperCaseCurrencyCode,
      combined: `${amountFormatted} ${upperCaseCurrencyCode}`,
    }
  }
}
