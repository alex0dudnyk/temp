// typescript
"use client"

import React, { useLayoutEffect, useRef, useState } from "react"
import { useTheme } from "@/lib/context/theme-context"

type AccordionProps = {
  id?: string
  question: string
  answer: React.ReactNode
  transitionMs?: number
  initiallyOpen?: boolean
  className?: string
}

const expandIcon = (
  <svg
    width="25"
    height="25"
    viewBox="0 0 25 25"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
  >
    <path
      fillRule="evenodd"
      clipRule="evenodd"
      d="M12.5 23.75C18.7132 23.75 23.75 18.7132 23.75 12.5C23.75 6.28681 18.7132 1.25 12.5 1.25C6.28681 1.25 1.25 6.28681 1.25 12.5C1.25 18.7132 6.28681 23.75 12.5 23.75ZM12.5 25C19.4036 25 25 19.4036 25 12.5C25 5.59644 19.4036 0 12.5 0C5.59644 0 0 5.59644 0 12.5C0 19.4036 5.59644 25 12.5 25Z"
      fill="#333333"
      fill-opacity="0.3"
    />
    <path
      fillRule="evenodd"
      clipRule="evenodd"
      d="M5.625 12.5C5.625 12.1548 5.90481 11.875 6.25 11.875H18.75C19.0952 11.875 19.375 12.1548 19.375 12.5C19.375 12.8452 19.0952 13.125 18.75 13.125H6.25C5.90481 13.125 5.625 12.8452 5.625 12.5Z"
      fill="#333333"
    />
    <path
      fillRule="evenodd"
      clipRule="evenodd"
      d="M12.5 5.625C12.8452 5.625 13.125 5.90481 13.125 6.25V18.75C13.125 19.0952 12.8452 19.375 12.5 19.375C12.1548 19.375 11.875 19.0952 11.875 18.75V6.25C11.875 5.90481 12.1548 5.625 12.5 5.625Z"
      fill="#333333"
    />
  </svg>
)

const collapseIcon = (
  <svg
    width="25"
    height="25"
    viewBox="0 0 25 25"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
  >
    <path
      fill-rule="evenodd"
      clip-rule="evenodd"
      d="M12.5 23.75C18.7132 23.75 23.75 18.7132 23.75 12.5C23.75 6.28681 18.7132 1.25 12.5 1.25C6.28681 1.25 1.25 6.28681 1.25 12.5C1.25 18.7132 6.28681 23.75 12.5 23.75ZM12.5 25C19.4036 25 25 19.4036 25 12.5C25 5.59644 19.4036 0 12.5 0C5.59644 0 0 5.59644 0 12.5C0 19.4036 5.59644 25 12.5 25Z"
      fill="#333333"
      fill-opacity="0.3"
    />
    <path
      fill-rule="evenodd"
      clip-rule="evenodd"
      d="M5.625 12.5C5.625 12.1548 5.90481 11.875 6.25 11.875H18.75C19.0952 11.875 19.375 12.1548 19.375 12.5C19.375 12.8452 19.0952 13.125 18.75 13.125H6.25C5.90481 13.125 5.625 12.8452 5.625 12.5Z"
      fill="#333333"
    />
  </svg>
)

const Accordion: React.FC<AccordionProps> = ({
  id,
  question,
  answer,
  transitionMs = 300,
  initiallyOpen = false,
  className = "",
}) => {
  const [isOpen, setIsOpen] = useState(initiallyOpen)
  const panelRef = useRef<HTMLDivElement | null>(null)

  const { colors } = useTheme()

  const prefersReducedMotion =
    typeof window !== "undefined" &&
    !!window.matchMedia &&
    window.matchMedia("(prefers-reduced-motion: reduce)").matches

  const toggle = () => setIsOpen((v) => !v)

  useLayoutEffect(() => {
    const panel = panelRef.current
    if (!panel) return

    const measured = panel.scrollHeight
    panel.style.overflow = "hidden"
    panel.style.transition = prefersReducedMotion
      ? "none"
      : `max-height ${transitionMs}ms ease, opacity ${Math.max(
          120,
          transitionMs / 3
        )}ms ease`
    panel.style.opacity = isOpen ? "1" : "0"
    panel.style.maxHeight = isOpen ? `${measured}px` : "0px"
    panel.style.pointerEvents = isOpen ? "auto" : "none"
  }, [isOpen, prefersReducedMotion, transitionMs])

  const panelId = id ?? `faq-panel-${Math.random().toString(36).slice(2, 9)}`
  const buttonId = `faq-btn-${panelId}`

  return (
    <article className={className}>
      <div
        className="rounded-[10px] shadow-sm bg-[white] overflow-hidden border px-[30px] py-5"
        style={{ borderColor: colors.headerBorder }}
      >
        <header>
          <button
            id={buttonId}
            aria-controls={panelId}
            aria-expanded={isOpen}
            onClick={toggle}
            className="w-full text-left flex items-center justify-between gap-4 focus:outline-none"
            style={{ color: colors.primary }}
            onKeyDown={(e) => {
              if (e.key === "Enter" || e.key === " ") {
                e.preventDefault()
                toggle()
              }
            }}
          >
            <span className="font-semibold">{question}</span>
            <span>{isOpen ? collapseIcon : expandIcon}</span>
          </button>
        </header>

        <section
          id={panelId}
          role="region"
          aria-labelledby={buttonId}
          aria-hidden={!isOpen}
          ref={panelRef}
          style={{
            maxHeight: isOpen ? undefined : "0px",
            opacity: isOpen ? undefined : 0,
            color: colors.text,
          }}
        >
          <div className="pt-4">{answer}</div>
        </section>
      </div>
    </article>
  )
}

export default Accordion
