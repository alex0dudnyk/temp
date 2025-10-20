// src/modules/terms/components/accordion/index.tsx
"use client"

import React, { useLayoutEffect, useRef, useState } from "react"

type AccordionProps = {
  id?: string
  question: string
  answer: React.ReactNode
  colors?: { primary?: string; text?: string }
  transitionMs?: number
  initiallyOpen?: boolean
  className?: string
}

const Accordion: React.FC<AccordionProps> = ({
  id,
  question,
  answer,
  colors = { primary: "#000", text: "#000" },
  transitionMs = 300,
  initiallyOpen = false,
  className = "",
}) => {
  const [isOpen, setIsOpen] = useState(initiallyOpen)
  const panelRef = useRef<HTMLDivElement | null>(null)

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
  }, [isOpen, prefersReducedMotion, transitionMs])

  const panelId = id ?? `faq-panel-${Math.random().toString(36).slice(2, 9)}`
  const buttonId = `faq-btn-${panelId}`

  return (
    <article className={className}>
      <div
        className="rounded-lg shadow-sm bg-[white] overflow-hidden"
        style={{
          borderColor: isOpen ? colors.primary : "transparent",
          borderWidth: isOpen ? 1 : 0,
          transition: prefersReducedMotion
            ? "none"
            : `border-color ${transitionMs}ms ease`,
        }}
      >
        <header>
          <button
            id={buttonId}
            aria-controls={panelId}
            aria-expanded={isOpen}
            onClick={toggle}
            className="w-full text-left px-4 py-3 flex items-center justify-between gap-4 focus:outline-none"
            style={{ color: colors.primary }}
            onKeyDown={(e) => {
              if (e.key === "Enter" || e.key === " ") {
                e.preventDefault()
                toggle()
              }
            }}
          >
            <span className="font-semibold">{question}</span>
            <span
              aria-hidden
              className={`transition-transform duration-150 ${
                isOpen ? "rotate-180" : "rotate-0"
              }`}
              style={{ display: "inline-block" }}
            >
              ▼
            </span>
          </button>
        </header>

        <section
          id={panelId}
          role="region"
          aria-labelledby={buttonId}
          aria-hidden={!isOpen}
          ref={panelRef}
          className="px-4 pb-4 text-sm"
          style={{
            maxHeight: isOpen ? undefined : "0px",
            opacity: isOpen ? undefined : 0,
            color: colors.text,
          }}
        >
          {answer}
        </section>
      </div>
    </article>
  )
}

export default Accordion
