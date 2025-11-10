// typescript
"use client"

import { updateCustomer } from "@/lib/data/customer"
import Input from "@/modules/common/components/input"
import { B2BCustomer } from "@/types/global"
import { HttpTypes } from "@medusajs/types"
import { clx, toast } from "@medusajs/ui"
import { MouseEventHandler, useEffect, useState } from "react"
import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"

interface IconProps {
  className?: string;
  onClick?: MouseEventHandler<SVGSVGElement>;
  title?: string;
}

const EditIcon = ({ className, onClick, title = "Edit" }: IconProps) => (
  <svg className={className} onClick={onClick} width="20" height="20" viewBox="0 0 24 24" fill="none"
       xmlns="http://www.w3.org/2000/svg" role="button" aria-label={title}>
    <path
      d="M12.9999 21.0004H20.9999M21.1739 6.81238C21.4357 6.55066 21.6434 6.23993 21.7851 5.89795C21.9268 5.55596 21.9998 5.18942 21.9998 4.81923C21.9999 4.44905 21.927 4.08249 21.7854 3.74047C21.6438 3.39845 21.4362 3.08767 21.1744 2.82588C20.9127 2.56409 20.602 2.35641 20.26 2.21471C19.918 2.07301 19.5515 2.00005 19.1813 2C18.8111 1.99995 18.4445 2.07282 18.1025 2.21444C17.7605 2.35606 17.4497 2.56366 17.1879 2.82538L3.84193 16.1744C3.60975 16.4059 3.43805 16.6909 3.34193 17.0044L2.02093 21.3564C1.99509 21.4429 1.99314 21.5347 2.01529 21.6222C2.03743 21.7097 2.08285 21.7896 2.14673 21.8534C2.21061 21.9172 2.29055 21.9624 2.37809 21.9845C2.46563 22.0065 2.55749 22.0044 2.64393 21.9784L6.99693 20.6584C7.3101 20.5631 7.59511 20.3925 7.82693 20.1614L21.1739 6.81238Z"
      stroke="black" strokeOpacity="0.7" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
  </svg>
)

const SaveIcon = ({ className, onClick, title = "Save" }: IconProps) => (
  <svg className={className} onClick={onClick} width="20" height="20" viewBox="0 0 24 24" fill="none"
       xmlns="http://www.w3.org/2000/svg" role="button" aria-label={title}>
    <path d="M20 6L9 17L4 12" stroke="black" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
  </svg>
)

const CancelIcon = ({ className, onClick, title = "Cancel" }: IconProps) => (
  <svg className={className} onClick={onClick} width="20" height="20" viewBox="0 0 24 24" fill="none"
       xmlns="http://www.w3.org/2000/svg" role="button" aria-label={title}>
    <path d="M18 6L6 18M6 6L18 18" stroke="black" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
  </svg>
)

type EditSection = "personal" | "contacts" | "social" | null

// Local draft type used for UI editing (email remains local, social stored in localStorage)
type LocalCustomerDraft = {
  first_name?: string;
  last_name?: string;
  email?: string;
  phone?: string;
  telegram?: string;
  discord?: string;
}

const SOCIAL_TELEGRAM_KEY = "social_telegram"
const SOCIAL_DISCORD_KEY = "social_discord"

const ProfileCard = ({ customer }: { customer: B2BCustomer }) => {
  const { t } = useTranslation()
  const [isSaving, setIsSaving] = useState(false)
  const theme = useTheme();
  const colors = theme?.colors;

  const { first_name, last_name, phone, email } = customer

  const [customerData, setCustomerData] = useState<LocalCustomerDraft>({
    first_name: first_name ?? undefined,
    last_name: last_name ?? undefined,
    phone: phone ?? undefined,
    email: email ?? undefined,
  })

  const [editSection, setEditSection] = useState<EditSection>(null)

  // Initialize social fields from localStorage on mount
  useEffect(() => {
    const telegram = typeof window !== "undefined" ? localStorage.getItem(SOCIAL_TELEGRAM_KEY) ?? undefined : undefined
    const discord = typeof window !== "undefined" ? localStorage.getItem(SOCIAL_DISCORD_KEY) ?? undefined : undefined
    setCustomerData((prev) => ({ ...prev, telegram, discord }))
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  const handleSave = async () => {
    setIsSaving(true)

    if (editSection === "social") {
      // Persist social fields to localStorage only
      try {
        if (typeof window !== "undefined") {
          localStorage.setItem(SOCIAL_TELEGRAM_KEY, customerData.telegram ?? "")
          localStorage.setItem(SOCIAL_DISCORD_KEY, customerData.discord ?? "")
        }
        toast.success(t('customerUpdated'))
      } catch (e) {
        toast.error("Error saving social data");
        console.error(e)
      } finally {
        setIsSaving(false)
        setEditSection(null)
      }
      return
    }

    // Build payload with only fields accepted by the backend (exclude email and social)
    const payload: Partial<HttpTypes.StoreUpdateCustomer> = {
      first_name: customerData.first_name,
      last_name: customerData.last_name,
      phone: customerData.phone,
    }

    await updateCustomer(payload as HttpTypes.StoreUpdateCustomer)
      .then(() => toast.success(t('customerUpdated')))
      .catch((e) => {
        toast.error("Error updating customer");
        console.log(e);
      })

    setIsSaving(false)
    setEditSection(null)
  }

  const handleCancel = () => {
    // reset local draft to original customer values and reload social from localStorage
    const telegram = typeof window !== "undefined" ? localStorage.getItem(SOCIAL_TELEGRAM_KEY) ?? undefined : undefined
    const discord = typeof window !== "undefined" ? localStorage.getItem(SOCIAL_DISCORD_KEY) ?? undefined : undefined

    setCustomerData({
      first_name: customer.first_name ?? undefined,
      last_name: customer.last_name ?? undefined,
      phone: customer.phone ?? undefined,
      email: customer.email ?? undefined,
      telegram,
      discord,
    })
    setEditSection(null)
  }

  return (
    <div className="mb-8 flex flex-col gap-y-4">
      <h2
        className="text-[32px] leading-8 font-bold mt-8 mb-6"
        style={{ color: colors?.primary }}
      >
        {t("personalData")}
      </h2>

      <div
        className="p-[35px] rounded-[20px] overflow-hidden border border-black/10"
        style={{ backgroundColor: colors?.cardBg }}
      >
        <div className={clx("grid grid-cols-[1fr_auto_1fr] gap-x-[35px]")}>
          <div>
            <span className="flex items-center gap-x-5 mb-4">
              <h3
                className="text-2xl font-bold"
                style={{ color: colors?.primary }}
              >
                {t("personalData")}
              </h3>

              {editSection === "personal" ? (
                <div className="flex items-center gap-x-2">
                  <SaveIcon className="cursor-pointer" onClick={handleSave} />
                  <CancelIcon
                    className="cursor-pointer"
                    onClick={handleCancel}
                  />
                </div>
              ) : (
                <EditIcon
                  className="cursor-pointer"
                  onClick={() => setEditSection("personal")}
                />
              )}
            </span>

            <div
              className="flex gap-x-6 mb-10"
              onKeyDown={(e) => {
                if (e.key === "Enter") {
                  e.preventDefault()
                  handleSave()
                }
              }}
            >
              <div className="flex flex-col gap-y-[10px] text-black/50">
                <span className="min-w-[130px]">{t("firstName")}:</span>
                <span className="min-w-[130px]">{t("lastName")}:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors?.primary }}
              >
                {editSection === "personal" ? (
                  <>
                    <input
                      name="first_name"
                      className="bg-transparent outline-none border-b border-black/20"
                      value={customerData.first_name || ""}
                      onChange={(e) =>
                        setCustomerData({
                          ...customerData,
                          first_name: e.target.value,
                        })
                      }
                    />
                    <input
                      name="last_name"
                      className="bg-transparent outline-none border-b border-black/20 "
                      value={customerData.last_name || ""}
                      onChange={(e) =>
                        setCustomerData({
                          ...customerData,
                          last_name: e.target.value,
                        })
                      }
                    />
                  </>
                ) : (
                  <>
                    <span className="border-b border-transparent">
                      {customer.first_name}
                    </span>
                    <span className="border-b border-transparent">
                      {customer.last_name}
                    </span>
                  </>
                )}
              </div>
            </div>

            <span className="flex items-center gap-x-5 mb-4">
              <h3
                className="text-2xl font-bold"
                style={{ color: colors?.primary }}
              >
                {t("contacts")}
              </h3>

              {editSection === "contacts" ? (
                <div className="flex items-center gap-x-2">
                  <SaveIcon className="cursor-pointer" onClick={handleSave} />
                  <CancelIcon
                    className="cursor-pointer"
                    onClick={handleCancel}
                  />
                </div>
              ) : (
                <EditIcon
                  className="cursor-pointer"
                  onClick={() => setEditSection("contacts")}
                />
              )}
            </span>

            <div className="flex gap-x-6">
              <div className="flex flex-col gap-y-[10px] text-black/50">
                <span className="min-w-[130px]">{t("email")}:</span>
                <span className="min-w-[130px]">{t("phone")}::</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors?.primary }}
              >
                {editSection === "contacts" ? (
                  <>
                    <input
                      name="email"
                      className="bg-transparent outline-none border-b border-black/20"
                      value={customerData.email || ""}
                      onChange={(e) =>
                        setCustomerData({
                          ...customerData,
                          email: e.target.value,
                        })
                      }
                    />
                    <input
                      name="phone"
                      className="bg-transparent outline-none border-b border-black/20"
                      value={customerData.phone || ""}
                      onChange={(e) =>
                        setCustomerData({
                          ...customerData,
                          phone: e.target.value,
                        })
                      }
                    />
                  </>
                ) : (
                  <>
                    <span className="border-b border-transparent">
                      {customer.email}
                    </span>
                    <span className="border-b border-transparent">
                      {customer.phone}
                    </span>
                  </>
                )}
              </div>
            </div>
          </div>

          <div className="h-full border-r border-black/10" />

          <div>
            <span className="flex items-center gap-x-5 mb-4">
              <h3
                className="text-2xl font-bold"
                style={{ color: colors?.primary }}
              >
                Nicknames
              </h3>
              <EditIcon
                onClick={() => toast.info(t("notImplemented"))}
              ></EditIcon>
            </span>

            <div className="flex gap-x-6">
              <div className="flex flex-col gap-y-[10px] mb-10 text-black/50">
                <span className="min-w-[130px]">WOW:</span>
                <span className="min-w-[130px]">FIFA:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors?.primary }}
              >
                <span>Lorem Ipsum</span>
                <span>Lorem Ipsum</span>
              </div>
            </div>

            {/* Social section - Telegram & Discord */}
            <span className="flex items-center gap-x-5 mb-4 mt-6">
              <h3
                className="text-2xl font-bold"
                style={{ color: colors?.primary }}
              >
                Social
              </h3>

              {editSection === "social" ? (
                <div className="flex items-center gap-x-2">
                  <SaveIcon className="cursor-pointer" onClick={handleSave} />
                  <CancelIcon
                    className="cursor-pointer"
                    onClick={handleCancel}
                  />
                </div>
              ) : (
                <EditIcon
                  className="cursor-pointer"
                  onClick={() => setEditSection("social")}
                />
              )}
            </span>

            <div className="flex gap-x-6 mb-6">
              <div className="flex flex-col gap-y-[10px] mb-10 text-black/50">
                <span className="min-w-[130px]">Telegram:</span>
                <span className="min-w-[130px]">Discord:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors?.primary }}
              >
                {editSection === "social" ? (
                  <>
                    <input
                      name="telegram"
                      className="bg-transparent outline-none border-b border-black/20"
                      value={customerData.telegram || ""}
                      onChange={(e) =>
                        setCustomerData({
                          ...customerData,
                          telegram: e.target.value,
                        })
                      }
                    />
                    <input
                      name="discord"
                      className="bg-transparent outline-none border-b border-black/20"
                      value={customerData.discord || ""}
                      onChange={(e) =>
                        setCustomerData({
                          ...customerData,
                          discord: e.target.value,
                        })
                      }
                    />
                  </>
                ) : (
                  <>
                    <span className="border-b border-transparent">
                      {customerData.telegram || "-"}
                    </span>
                    <span className="border-b border-transparent">
                      {customerData.discord || "-"}
                    </span>
                  </>
                )}
              </div>
            </div>

            <span className="flex items-center gap-x-5 mb-4">
              <h3
                className="text-2xl font-bold"
                style={{ color: colors?.primary }}
              >
                Security
              </h3>
              <EditIcon
                onClick={() => toast.info(t("notImplemented"))}
              ></EditIcon>
            </span>

            <div className="flex gap-x-6">
              <div className="flex flex-col gap-y-[10px] text-black/50">
                <span className="min-w-[130px]">{t('password')}:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors?.primary }}
              >
                <span>**************</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default ProfileCard