import { IconProps } from "types/icon"

export default function ShoppingBag({
  size = 24,
  color = "currentColor",
  ...props
}: IconProps) {
  return (
    <svg
      xmlns="http://www.w3.org/2000/svg"
      width={size}
      height={size}
      fill="none"
      viewBox="0 0 24 24"
      stroke={color}
      strokeWidth="1.5"
      strokeLinecap="round"
      strokeLinejoin="round"
      {...props}
    >
      <path d="M3.55461 14.257C2.83661 10.904 2.47661 9.227 3.37761 8.114C4.27761 7 5.99261 7 9.42161 7H14.5776C18.0076 7 19.7206 7 20.6216 8.114C21.5226 9.228 21.1626 10.904 20.4446 14.257L20.0156 16.257C19.5286 18.53 19.2856 19.666 18.4606 20.333C17.6356 21 16.4736 21 14.1496 21H9.84962C7.52562 21 6.36361 21 5.53961 20.333C4.71361 19.666 4.46961 18.53 3.98361 16.257L3.55461 14.257Z"/>
      <path d="M8 12H16M10 15H14M18 9L15 3M6 9L9 3"/>
    </svg>
  )
}
