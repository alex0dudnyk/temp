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
  } catch (error){
    const formattedAmount = new Intl.NumberFormat(locale, {
      minimumFractionDigits,
      maximumFractionDigits,
    }).format(amount)

    return `${formattedAmount} ${upperCaseCurrencyCode}`
  }
}