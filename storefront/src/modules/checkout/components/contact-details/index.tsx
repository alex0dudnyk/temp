"use client"

import { useTranslation } from "@/hooks/use-translation"
import { setContactDetails } from "@/lib/data/cart"
import Button from "@/modules/common/components/button"
import { B2BCart, B2BCustomer } from "@/types"
import { Container, Heading } from "@medusajs/ui"
import { useRouter } from "next/navigation"
import {
  useActionState,
  useEffect,
  useMemo,
  useRef,
  useState,
  useTransition,
} from "react"
import ContactDetailsForm from "../contact-details-form"
import ErrorMessage from "../error-message"

const ContactDetails = ({
  cart,
  customer,
}: {
  cart: B2BCart | null
  customer: B2BCustomer | null
}) => {
  if (!cart) return null

  const [message, formAction] = useActionState(setContactDetails, null)
  const router = useRouter()
  const { t } = useTranslation()

  const serverValues = useMemo(
    () => ({
      email: cart.email || "",
      account_login: cart.metadata?.account_login?.toString() || "",
      account_password: cart.metadata?.account_password?.toString() || "",
      backup_code_1: cart.metadata?.backup_code_1?.toString() || "",
      backup_code_2: cart.metadata?.backup_code_2?.toString() || "",
      backup_code_3: cart.metadata?.backup_code_3?.toString() || "",
    }),
    [cart]
  )

  const [values, setValues] = useState<Record<string, string>>(serverValues)
  const [isPending, startTransition] = useTransition()
  const [invalid, setInvalid] = useState<Record<string, boolean>>({})
  const wasPending = useRef(false)
  useEffect(() => {
    setValues(serverValues)
  }, [serverValues])

  // Refresh після завершення транзакції
  useEffect(() => {
    if (isPending) {
      wasPending.current = true
    } else if (wasPending.current) {
      wasPending.current = false
      router.refresh()
    }
  }, [isPending])

  const isComplete =
    !!serverValues.email &&
    !!serverValues.account_login &&
    !!serverValues.account_password &&
    !!serverValues.backup_code_1 &&
    !!serverValues.backup_code_2 &&
    !!serverValues.backup_code_3

  const isDirty = useMemo(() => {
    return (
      values.email !== serverValues.email ||
      values.account_login !== serverValues.account_login ||
      values.account_password !== serverValues.account_password ||
      values.backup_code_1 !== serverValues.backup_code_1 ||
      values.backup_code_2 !== serverValues.backup_code_2 ||
      values.backup_code_3 !== serverValues.backup_code_3
    )
  }, [values, serverValues])

  useEffect(() => {
    const onValidate = () => {
      const next: Record<string, boolean> = {}
      next.email = !cart?.email
      next.account_login = !cart?.metadata?.account_login
      next.account_password = !cart?.metadata?.account_password
      next.backup_code_1 = !cart?.metadata?.backup_code_1
      next.backup_code_2 = !cart?.metadata?.backup_code_2
      next.backup_code_3 = !cart?.metadata?.backup_code_3
      setInvalid(next)
    }
    window.addEventListener("checkout:validate", onValidate)
    return () => window.removeEventListener("checkout:validate", onValidate)
  }, [values])

  const handleFieldChange = (name: string, value: string) => {
    setValues((prev) => ({ ...prev, [name]: value }))
    setInvalid((prev) => ({ ...prev, [name]: false }))
  }

  const handleSave = () => {
    const formData = new FormData()
    Object.entries(values).forEach(([key, value]) =>
      formData.append(key, value)
    )
    startTransition(() => {
      formAction(formData)
    })

    setInvalid({
      email: false,
      account_login: false,
      account_password: false,
      backup_code_1: false,
      backup_code_2: false,
      backup_code_3: false,
    })
  }

  // TODO: we are using the same form for contact details and delivery details, in future we should split them into two different forms as we will save messenger details in the future

  return (
    <div>
      <div className="flex flex-col">
        <Heading
          level="h2"
          className="flex flex-row text-xl gap-x-2 items-center font-medium mb-[20px] font-bold"
        >
          Delivery Details
        </Heading>
        <Container className="theme-card p-[30px] rounded-[20px]">
          <ContactDetailsForm
            values={values}
            onChange={handleFieldChange}
            disabled={isPending}
            invalid={invalid}
          />
          {isDirty && (
            <div className="flex justify-end pt-2">
              <Button
                onClick={handleSave}
                isLoading={isPending}
                disabled={isPending}
              >
                {t("save")}
              </Button>
            </div>
          )}
          <ErrorMessage error={message} data-testid="address-error-message" />
        </Container>
      </div>
    </div>
  )
}

export default ContactDetails
