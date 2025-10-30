"use client"

import { updateCustomer } from "@/lib/data/customer"
import Button from "@/modules/common/components/button"
import Input from "@/modules/common/components/input"
import { B2BCustomer } from "@/types/global"
import { HttpTypes } from "@medusajs/types"
import { Container, Text, clx, toast } from "@medusajs/ui"
import { MouseEventHandler, useState } from "react"
import { useTranslation } from "@/hooks/use-translation"
import { useTheme } from "@/lib/context/theme-context"


interface EditIconProps {
  className?: string;
  onClick?: MouseEventHandler<SVGSVGElement>;
}

const EditIcon = ({className, onClick}: EditIconProps) => {
  return (
    <svg className={className} onClick={onClick} width="24" height="24" viewBox="0 0 24 24" fill="none"
         xmlns="http://www.w3.org/2000/svg">
      <path
        d="M12.9999 21.0004H20.9999M21.1739 6.81238C21.4357 6.55066 21.6434 6.23993 21.7851 5.89795C21.9268 5.55596 21.9998 5.18942 21.9998 4.81923C21.9999 4.44905 21.927 4.08249 21.7854 3.74047C21.6438 3.39845 21.4362 3.08767 21.1744 2.82588C20.9127 2.56409 20.602 2.35641 20.26 2.21471C19.918 2.07301 19.5515 2.00005 19.1813 2C18.8111 1.99995 18.4445 2.07282 18.1025 2.21444C17.7605 2.35606 17.4497 2.56366 17.1879 2.82538L3.84193 16.1744C3.60975 16.4059 3.43805 16.6909 3.34193 17.0044L2.02093 21.3564C1.99509 21.4429 1.99314 21.5347 2.01529 21.6222C2.03743 21.7097 2.08285 21.7896 2.14673 21.8534C2.21061 21.9172 2.29055 21.9624 2.37809 21.9845C2.46563 22.0065 2.55749 22.0044 2.64393 21.9784L6.99693 20.6584C7.3101 20.5631 7.59511 20.3925 7.82693 20.1614L21.1739 6.81238Z"
        stroke="black" stroke-opacity="0.7" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
    </svg>
  )
}

const ProfileCard = ({ customer }: { customer: B2BCustomer }) => {
  const { t } = useTranslation()
  const [isEditing, setIsEditing] = useState(false)
  const [isSaving, setIsSaving] = useState(false)
  const { colors } = useTheme();

  const { first_name, last_name, phone } = customer

  const [customerData, setCustomerData] = useState({
    first_name,
    last_name,
    phone,
  } as HttpTypes.StoreUpdateCustomer)

  const handleSave = async () => {
    setIsSaving(true)
    await updateCustomer(customerData).catch(() => {
      toast.error("Error updating customer")
    })
    setIsSaving(false)
    setIsEditing(false)

    toast.success(t('customerUpdated'))
  }

  return (
    <div className="mb-8 flex flex-col gap-y-4">
      <h2
        className="text-[32px] leading-8 font-bold mt-8 mb-6"
        style={{ color: colors?.primary }}
      >
        Personal Data
      </h2>

      <div className="p-[35px] rounded-[20px] overflow-hidden border border-black/10" style={{ backgroundColor: colors?.cardBg }}>
        <form
          className={clx(
            "grid grid-cols-2 gap-4 border-b border-neutral-200 overflow-hidden transition-all duration-300 ease-in-out",
            {
              "max-h-[244px] opacity-100": isEditing,
              "max-h-0 opacity-0": !isEditing,
            }
          )}
          onKeyDown={(e) => {
            if (e.key === "Enter") {
              e.preventDefault()
              handleSave()
            }
          }}
        >
          <div className="flex flex-col gap-y-2">
            <Text className="font-medium text-neutral-950">First Name</Text>
            <Input
              label="First Name"
              name="first_name"
              value={customerData.first_name}
              onChange={(e) =>
                setCustomerData({
                  ...customerData,
                  first_name: e.target.value,
                })
              }
            />
          </div>
          <div className="flex flex-col gap-y-2">
            <Text className="font-medium text-neutral-950">Last Name</Text>
            <Input
              label="Last Name"
              name="last_name"
              value={customerData.last_name}
              onChange={(e) =>
                setCustomerData({
                  ...customerData,
                  last_name: e.target.value,
                })
              }
            />
          </div>
          <div className="flex flex-col gap-y-2">
            <Text className="font-medium text-neutral-950">Email</Text>
            <Text className=" text-neutral-500">{customer.email}</Text>
          </div>
          <div className="flex flex-col gap-y-2">
            <Text className="font-medium text-neutral-950">Phone</Text>
            <Input
              label="Phone"
              name="phone"
              value={customerData.phone}
              onChange={(e) =>
                setCustomerData({ ...customerData, phone: e.target.value })
              }
            />
          </div>
        </form>
        <div
          className={clx("grid grid-cols-[1fr_auto_1fr] gap-x-[35px]", {})}
          // className={clx(
          //   "grid grid-cols-2",
          //   // {
          //   //   "opacity-0 max-h-0": isEditing,
          //   //   "opacity-100 max-h-[214px]": !isEditing,
          //   // }
          // )}
        >

          <div>
            <span className="flex items-center gap-x-5 mb-4">
              <h3 className="text-2xl font-bold" style={{ color: colors?.primary }}>Personal Data</h3>
              <EditIcon onClick={() => toast.info(t('notImplemented'))}></EditIcon>
            </span>

            <div className="flex gap-x-6 mb-10">
              <div className="flex flex-col gap-y-[10px] text-black/50">
                <span className="min-w-[130px]">First Name:</span>
                <span className="min-w-[130px]">Last Name:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors.primary }}
              >
                <span>{customer.first_name}</span>
                <span>{customer.last_name}</span>
              </div>
            </div>

            <span className="flex items-center gap-x-5 mb-4">
              <h3 className="text-2xl font-bold" style={{ color: colors?.primary }}>Contacts</h3>
              <EditIcon onClick={() => toast.info(t('notImplemented'))}></EditIcon>
            </span>

            <div className="flex gap-x-6">
              <div className="flex flex-col gap-y-[10px] text-black/50">
                <span className="min-w-[130px]">Email:</span>
                <span className="min-w-[130px]">Phone:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors.primary }}
              >
                <span>{customer.email}</span>
                <span>{customer.phone}</span>
              </div>
            </div>
          </div>

          <div className="h-full border-r border-black/10" />

          <div>
            <span className="flex items-center gap-x-5 mb-4">
              <h3 className="text-2xl font-bold" style={{ color: colors?.primary }}>Nicknames</h3>
              <EditIcon onClick={() => toast.info(t('notImplemented'))}></EditIcon>
            </span>

            <div className="flex gap-x-6">
              <div className="flex flex-col gap-y-[10px] mb-10 text-black/50">
                <span className="min-w-[130px]">WOW:</span>
                <span className="min-w-[130px]">FIFA:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors.primary }}
              >
                <span>Lorem Ipsum</span>
                <span>Lorem Ipsum</span>
              </div>
            </div>

            <span className="flex items-center gap-x-5 mb-4">
              <h3 className="text-2xl font-bold" style={{ color: colors?.primary }}>Security</h3>
              <EditIcon onClick={() => toast.info(t('notImplemented'))}></EditIcon>
            </span>

            <div className="flex gap-x-6">
              <div className="flex flex-col gap-y-[10px] text-black/50">
                <span className="min-w-[130px]">Password:</span>
              </div>

              <div
                className="flex flex-col font-bold gap-y-[10px]"
                style={{ color: colors.primary }}
              >
                <span>**************</span>
              </div>
            </div>
          </div>

        </div>

        {/*<div className="flex items-center justify-end gap-2 bg-neutral-50 p-4">*/}
        {/*  {isEditing ? (*/}
        {/*    <>*/}
        {/*      <Button*/}
        {/*        variant="secondary"*/}
        {/*        onClick={() => setIsEditing(false)}*/}
        {/*        disabled={isSaving}*/}
        {/*      >*/}
        {/*        Cancel*/}
        {/*      </Button>*/}
        {/*      <Button*/}
        {/*        variant="primary"*/}
        {/*        onClick={handleSave}*/}
        {/*        isLoading={isSaving}*/}
        {/*      >*/}
        {/*        Save*/}
        {/*      </Button>*/}
        {/*    </>*/}
        {/*  ) : (*/}
        {/*    <Button variant="secondary" onClick={() => setIsEditing(true)}>*/}
        {/*      Edit*/}
        {/*    </Button>*/}
        {/*  )}*/}
        {/*</div>*/}
      </div>
    </div>
  )
}

export default ProfileCard
