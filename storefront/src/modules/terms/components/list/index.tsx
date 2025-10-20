import React from "react"

type ListProps = {
  children: React.ReactNode
  bulletColor?: string
  className?: string
}

const List: React.FC<ListProps> = ({ children, bulletColor, className = "" }) => {
  return (
    <ul className={className}>
      {React.Children.map(children, (child, idx) => {
        if (!React.isValidElement(child)) return null

        // preserve any className on the passed <li>
        const childClass = (child.props as any).className ? (child.props as any).className : ""

        return (
          <li key={idx} className={`flex items-start gap-3 ${childClass}`}>
            <span
              aria-hidden
              style={{ background: bulletColor ?? "currentColor" }}
              className="mt-[10px] w-1 h-1 rounded-full flex-shrink-0"
            />
            <div className="flex-1">
              {(child.props as any).children}
            </div>
          </li>
        )
      })}
    </ul>
  )
}

export default List