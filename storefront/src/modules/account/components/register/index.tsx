"use client"

import { currencySymbolMap } from "@/lib/constants"
import { signup } from "@/lib/data/customer"
import { LOGIN_VIEW } from "@/modules/account/templates/login-template"
import ErrorMessage from "@/modules/checkout/components/error-message"
import { SubmitButton } from "@/modules/checkout/components/submit-button"
import Input from "@/modules/common/components/input"
import { HttpTypes } from "@medusajs/types"
import { Checkbox, Label, RadioGroup, Select, Text } from "@medusajs/ui"
import { ChangeEvent, useActionState, useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useTranslation } from "@/hooks/use-translation"
import CustomCheckbox from "@/modules/common/components/checkbox"
import ThemeButton from "@/modules/common/components/theme-button"
import { useTheme } from "@/lib/context/theme-context"
import LocalizedClientLink from "@/modules/common/components/localized-client-link"

type Props = {
  setCurrentView: (view: LOGIN_VIEW) => void
  regions: HttpTypes.StoreRegion[]
}

interface FormData {
  email: string
  first_name: string
  last_name: string
  customer_type: string
  company_name: string
  password: string
  company_address: string
  company_city: string
  company_state: string
  company_zip: string
  company_country: string
  currency_code: string
}

const initialFormData: FormData = {
  email: "",
  first_name: "",
  last_name: "",
  customer_type: "B2C",
  company_name: "",
  password: "",
  company_address: "",
  company_city: "",
  company_state: "",
  company_zip: "",
  company_country: "",
  currency_code: "",
}

const placeholder = ({
  placeholder,
  required,
}: {
  placeholder: string
  required: boolean
}) => {
  return (
    <span className="text-ui-fg-muted">
      {placeholder}
      {required && <span className="text-ui-fg-error">*</span>}
    </span>
  )
}

const Register = ({ setCurrentView, regions }: Props) => {
  const { t } = useTranslation()
  const [message, formAction] = useActionState(signup, null)
  const [termsAccepted, setTermsAccepted] = useState(false)
  const [formData, setFormData] = useState<FormData>(initialFormData)
  const router = useRouter()
  const { colors } = useTheme();

  useEffect(() => {
    if (message === "success") {
      router.refresh()
    }
  }, [message, router])

  const handleChange = (
    e: ChangeEvent<HTMLInputElement | HTMLSelectElement>
  ) => {
    const { name, value } = e.target
    setFormData((prev) => ({
      ...prev,
      [name]: value,
    }))
  }

  const handleSelectChange = (name: keyof FormData) => (value: string) => {
    setFormData((prev) => ({
      ...prev,
      [name]: value,
    }))
  }

  const isB2B = formData.customer_type === "B2B"
  
  const isValid =
    termsAccepted &&
    !!formData.email &&
    !!formData.first_name &&
    !!formData.last_name &&
    !!formData.password &&
    (isB2B ? (
      !!formData.company_name &&
      !!formData.company_address &&
      !!formData.company_city &&
      !!formData.company_zip &&
      !!formData.company_country &&
      !!formData.currency_code
    ) : true)

  const countryNames = regions
    .flatMap((region) =>
      region.countries?.map((country) => country?.display_name || country?.name)
    )
    .filter((country) => country !== undefined)

  const currencies = regions.map((region) => region.currency_code)

  return (
    <div
      className="max-w-[40rem] w-full h-full flex flex-col justify-center items-center gap-8 my-auto mt-14"
      data-testid="register-page"
    >
      <Text className="text-[2rem] text-primary font-semibold mb-2">
        {t("registerCTA")}
      </Text>
      <form className="w-full max-w-[25rem]" action={formAction}>
        <div className="flex flex-col w-full gap-y-[10px] mb-[30px]">
          <Input
            label={t('email')}
            name="email"
            required
            type="email"
            autoComplete="email"
            data-testid="email-input"
            className="pt-4 px-4"
            value={formData.email}
            onChange={handleChange}
          />
          <Input
            label={t('firstName')}
            name="first_name"
            required
            autoComplete="given-name"
            data-testid="first-name-input"
            className="pt-4 px-4"
            value={formData.first_name}
            onChange={handleChange}
          />
          <Input
            label={t('lastName')}
            name="last_name"
            required
            autoComplete="family-name"
            data-testid="last-name-input"
            className="pt-4 px-4"
            value={formData.last_name}
            onChange={handleChange}
          />
          {isB2B && (
            <Input
              label={t('companyName')}
              name="company_name"
              required
              autoComplete="organization"
              data-testid="company-name-input"
              className="pt-4 px-4"
              value={formData.company_name}
              onChange={handleChange}
            />
          )}
          <Input
            label={t('password')}
            name="password"
            required
            type="password"
            autoComplete="new-password"
            data-testid="password-input"
            className="pt-4 px-4"
            value={formData.password}
            onChange={handleChange}
          />
        </div>

        <ErrorMessage error={message === "success" ? null : message} data-testid="register-error" />
        <div className="flex items-center gap-2">
          <CustomCheckbox
            name="terms"
            data-testid="terms-checkbox"
            checked={termsAccepted}
            onChange={(checked) => setTermsAccepted(!termsAccepted)}
            id="terms-checkbox"
          ></CustomCheckbox>
          <Label
            id="terms-label"
            className="flex items-center gap-x-[3px] text-ui-fg-base !text-xs hover:cursor-pointer !transform-none"
            htmlFor="terms-checkbox"
            data-testid="terms-label"
          >
            {t('agreement')}
            <LocalizedClientLink href="/terms" target="_blank" className="font-bold">{t('termsOfService')}</LocalizedClientLink>
            {t('agreementAnd')}
            <LocalizedClientLink href="/privacy-policy" target="_blank" className="font-bold">{t('privacyNotice')}</LocalizedClientLink>
          </Label>
        </div>
        <ThemeButton
          data-testid="sign-in-button"
          type="submit"
          className="mt-[10px] w-full mb-[30px]"
          disabled={!isValid}
        >
          {t("register")}
        </ThemeButton>

        <span className="text-sm" style={{ color: colors.text }} >
        {t('alreadyMember')}{" "}
          <button
            onClick={() => setCurrentView(LOGIN_VIEW.LOG_IN)}
            style={{color: colors.primaryLighter }}
            className="underline font-bold"
          >
          {t('logIn')}
        </button>
        .
      </span>
      </form>
    </div>
  )
}

export default Register
