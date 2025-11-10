import React from "react"

type CheckboxProps = React.ButtonHTMLAttributes<HTMLInputElement> & {
  name: string
  checked: boolean
  onChange?: (event: React.ChangeEvent<HTMLInputElement>) => void
  disabled?: boolean
  className?: string
  dataTestId?: string
  invalid?: boolean
}

const CustomCheckbox: React.FC<CheckboxProps> = ({
  name,
  checked = true,
  onChange,
  disabled,
  className,
  dataTestId,
  invalid,
  ...props
}) => {
  const checkSvg =
    "data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCA2NDAgNjQwIj48IS0tIUZvbnQgQXdlc29tZSBGcmVlIHY3LjEuMCBieSBAZm9udGF3ZXNvbWUgLSBodHRwczovL2ZvbnRhd2Vzb21lLmNvbSBMaWNlbnNlIC0gaHR0cHM6Ly9mb250YXdlc29tZS5jb20vbGljZW5zZS9mcmVlIENvcHlyaWdodCAyMDI1IEZvbnRpY29ucywgSW5jLi0tPjxwYXRoIGQ9Ik01MzAuOCAxMzQuMWMxNC4zIDEwLjQgMTcuNSAzMC40IDcuMSA0NC43bC0yNTYgMzUyYy01LjUgNy42LTE0IDEyLjMtMjMuNCAxMy4xcy0xOC41LTIuNy0yNS4xLTkuM2wtMTI4LTEyOGMtMTIuNS0xMi41LTEyLjUtMzIuOCAwLTQ1LjNzMzIuOC0xMi41IDQ1LjMgMGwxMDEuNSAxMDEuNSAyMzQtMzIxLjdjMTAuNC0xNC4zIDMwLjQtMTcuNSA0NC43LTcuMXoiIGZpbGw9IndoaXRlIi8+PC9zdmc+"

  return (
    <input
      name={name}
      type="checkbox"
      role="checkbox"
      checked={checked}
      onChange={onChange}
      disabled={disabled}
      className={`border w-5 h-5 rounded-md appearance-none checked:bg-[#00D05D] custom-input ${
        invalid ? "!border-red-500" : "border-[#00D05D]"
      } ${className}`}
      data-testid={dataTestId}
      aria-checked={checked}
      style={{
        backgroundImage: checked ? `url('${checkSvg}')` : undefined,
        backgroundRepeat: "no-repeat",
        backgroundPosition: "center",
        backgroundSize: "70%",
      }}
      {...props}
    />
  )
}

export default CustomCheckbox
