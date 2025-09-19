import { IconProps } from "@/types/icon";

const ShoppingBagIcon = ({
  color = "currentColor",
  size = 24,
  ...attributes
}: IconProps) => (
  <svg
    width={size}
    height={size}
    viewBox="0 0 24 24"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
    {...attributes}
  >
    <path
      d="M3.55461 14.757C2.83661 11.404 2.47661 9.727 3.37761 8.614C4.27761 7.5 5.99261 7.5 9.42161 7.5H14.5776C18.0076 7.5 19.7206 7.5 20.6216 8.614C21.5226 9.728 21.1626 11.404 20.4446 14.757L20.0156 16.757C19.5286 19.03 19.2856 20.166 18.4606 20.833C17.6356 21.5 16.4736 21.5 14.1496 21.5H9.84962C7.52562 21.5 6.36361 21.5 5.53961 20.833C4.71361 20.166 4.46961 19.03 3.98361 16.757L3.55461 14.757Z"
      stroke={color}
      strokeWidth="1.5"
    />
    <path
      d="M8 12.5H16M10 15.5H14M18 9.5L15 3.5M6 9.5L9 3.5"
      stroke={color}
      strokeWidth="1.5"
      strokeLinecap="round"
      strokeLinejoin="round"
    />
  </svg>
);

export default ShoppingBagIcon;