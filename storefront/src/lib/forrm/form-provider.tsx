import { HTMLAttributes, ReactNode } from "react"

import { FormProvider, UseFormReturn } from "react-hook-form"

export interface FormProps extends HTMLAttributes<HTMLFormElement> {
  children: ReactNode
  methods: UseFormReturn<any>
  onSubmit?: VoidFunction
}

export const Form = ({ methods, children, onSubmit, ...rest }: FormProps) => {
  return (
    <FormProvider {...methods}>
      <form onSubmit={onSubmit} {...rest}>
        {children}
      </form>
    </FormProvider>
  )
}
