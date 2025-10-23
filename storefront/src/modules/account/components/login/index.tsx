import { login } from "@/lib/data/customer"
import { LOGIN_VIEW } from "@/modules/account/templates/login-template"
import ErrorMessage from "@/modules/checkout/components/error-message"
import { SubmitButton } from "@/modules/checkout/components/submit-button"
import Button from "@/modules/common/components/button"
import Input from "@/modules/common/components/input"
import { Text } from "@medusajs/ui"
import { useActionState, useState } from "react"
import { useTranslation } from "@/hooks/use-translation"
import CustomCheckbox from "@/modules/common/components/checkbox"
import ThemeButton from "@/modules/common/components/theme-button"

type Props = {
  setCurrentView: (view: LOGIN_VIEW) => void
}

const Login = ({ setCurrentView }: Props) => {
  const { t } = useTranslation()
  const [message, formAction] = useActionState(login, null)
  const [rememberMe, setRememberMe] = useState(false);

  return (
    <div
      className="max-w-[40rem] w-full h-full flex flex-col justify-center items-center gap-8 my-auto mt-14"
      data-testid="login-page"
    >
      <Text className="text-[2rem] leading-[1.2] text-center text-primary font-semibold">
        {t("loginCTA")}
      </Text>
      <form className="w-full max-w-[25rem]" action={formAction}>
        <div className="flex flex-col w-full gap-y-3">
          <Input
            label={t('email')}
            name="email"
            type="email"
            title="Enter a valid email address."
            autoComplete="email"
            required
            data-testid="email-input"
            className="pt-4 px-4"
          />
          <Input
            label={t('password')}
            name="password"
            type="password"
            autoComplete="current-password"
            required
            data-testid="password-input"
            className="mb-[18px] pt-4 px-4"
          />
          <div className="flex items-center gap-2">
            <CustomCheckbox
              name="remember_me"
              dataTestId="remember-me-checkbox"
              checked={rememberMe}
              onChange={() => setRememberMe(!rememberMe)}
            />
            <Text className="text-neutral-950 text-base-regular">
              {t("rememberMe")}
            </Text>
          </div>
        </div>
        <ErrorMessage error={message} data-testid="login-error-message" />
        <div className="flex flex-col gap-2">
          <ThemeButton
            data-testid="sign-in-button"
            type="submit"
            className="mt-[10px]"
          >
            {t("logIn")}
          </ThemeButton>

          <ThemeButton
            variant="secondary"
            onClick={() => setCurrentView(LOGIN_VIEW.REGISTER)}
            data-testid="register-button"
          >
            {t("register")}
          </ThemeButton>
        </div>
      </form>
    </div>
  )
}

export default Login
