import React from "react"
import { useTheme } from "@/lib/context/theme-context"

type ThemeButtonProps = React.ButtonHTMLAttributes<HTMLButtonElement> & {
  children: React.ReactNode
  variant?: "primary" | "secondary" | "action"
  className?: string
  disabled?: boolean
}

const buttonStyles = {
  primary: "text-[white] font-bold bg-gradient-to-r from-[#00D05D] to-[#04AD9F] border border-[#00667B] hover:opacity-50",
  secondary: "text-[#00667B] font-bold bg-transparent border border-[#00667B] hover:bg-[#00667B]/30",
  action: "text-[white] transition-colors bg-[#00D05D] hover:bg-[#00667B]",
}

const ThemeButton: React.FC<ThemeButtonProps> = ({ children, variant = "primary", className = "", disabled = false, ...rest }) => {
  // const { theme } = useTheme();

  return (
    <button
      className={`
        rounded-full flex justify-center items-center gap-2 h-10 px-10 duration-200
        ${disabled ? "opacity-50 pointer-events-none grayscale" : "cursor-pointer"}
        ${buttonStyles[variant]}
        ${className}
        `}
      {...rest}
    >
      {children}
    </button>
  )
}

export default ThemeButton
