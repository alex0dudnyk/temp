import { useTranslation } from "@/hooks/use-translation"
import Input from "@/modules/common/components/input"
import React from "react"

const ContactDetailsForm = ({
  values,
  onChange,
  disabled,
}: {
  values: Record<string, string>
  onChange: (name: string, value: string) => void
  disabled?: boolean
}) => {
  const { t } = useTranslation()

  const handleChange = (
    e: React.ChangeEvent<
      HTMLInputElement | HTMLInputElement | HTMLSelectElement
    >
  ) => {
    onChange(e.target.name, e.target.value)
  }

  return (
    <div className="flex flex-col small:grid small:grid-cols-2 gap-4 theme-card">
      <Input
        label={t("email")}
        name="email"
        autoComplete="email"
        value={values["email"] || ""}
        onChange={handleChange}
        required
        disabled={disabled}
        data-testid="email-input"
        className="small:col-span-2 bg-[white] hover:!bg-[white] focus:!bg-[white]"
      />
      <Input
        label="Account login"
        name="account_login"
        value={values["account_login"] || ""}
        onChange={handleChange}
        required
        disabled={disabled}
        data-testid="account-login-input"
        className="small:col-span-2 bg-[white] hover:!bg-[white] focus:!bg-[white]"
      />
      <Input
        label="Account password"
        name="account_password"
        value={values["account_password"] || ""}
        onChange={handleChange}
        required
        disabled={disabled}
        data-testid="account-password-input"
        className="small:col-span-2 bg-[white] hover:!bg-[white] focus:!bg-[white]"
      />
      <Input
        label="Backup code 1"
        name="backup_code_1"
        value={values["backup_code_1"] || ""}
        onChange={handleChange}
        required
        disabled={disabled}
        data-testid="backup-code-1-input"
        className="bg-[white] hover:!bg-[white] focus:!bg-[white]"
      />
      <Input
        label="Backup code 2"
        name="backup_code_2"
        value={values["backup_code_2"] || ""}
        onChange={handleChange}
        required
        disabled={disabled}
        data-testid="backup-code-2-input"
        className="bg-[white] hover:!bg-[white] focus:!bg-[white]"
      />
      <Input
        label="Backup code 3"
        name="backup_code_3"
        value={values["backup_code_3"] || ""}
        onChange={handleChange}
        required
        disabled={disabled}
        data-testid="backup-code-3-input"
        className="bg-[white] hover:!bg-[white] focus:!bg-[white]"
      />
    </div>
  )
}

export default ContactDetailsForm
