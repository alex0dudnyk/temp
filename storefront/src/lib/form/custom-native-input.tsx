import { FC, ChangeEvent } from "react"
import { Controller, useFormContext } from "react-hook-form"

export interface CustomNativeInputProps extends React.InputHTMLAttributes<HTMLInputElement> {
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
          value={field.value}
          onChange={(e: ChangeEvent<HTMLInputElement>) => {
            const value = e.target.value
            field.onChange(value)
          }}
          className={className || ""}
          {...props}
        />
      )}
    />
  )
}
