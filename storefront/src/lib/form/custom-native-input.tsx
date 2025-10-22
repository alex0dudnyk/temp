import { ChangeEvent, FC } from "react"
import { Controller, useFormContext } from "react-hook-form"

export interface CustomNativeInputProps
  extends React.InputHTMLAttributes<HTMLInputElement> {
  name: string
}

export const CustomNativeInput: FC<CustomNativeInputProps> = ({
  className,
  name,
  ...props
}) => {
  const { control } = useFormContext()

  return (
    <Controller
      name={name}
      control={control}
      render={({ field, fieldState: { error } }) => (
        <input
          {...field}
          value={props.value !== undefined ? (props.value as any) : field.value}
          onChange={(e: ChangeEvent<HTMLInputElement>) => {
            if (typeof props.onChange === "function") {
              // allow parent to fully control value updates
              ;(props.onChange as any)(e)
            } else {
              const value = e.target.value
              field.onChange(value)
            }
          }}
          className={className || ""}
          {...props}
        />
      )}
    />
  )
}
