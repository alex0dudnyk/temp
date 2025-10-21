"use client"

import React from "react"
import { useTheme } from "@/lib/context/theme-context"
import Accordion from "@/modules/terms/components/accordion"

const FAQTemplate: React.FC = () => {
  const { colors } = useTheme() || { colors: { primary: "#000000", text: "#000000" } }

  const items = Array.from({ length: 8 }).map((_, i) => ({
    id: `item-${i}`,
    question: "Lorem ipsum dolor sit amet consectetur?",
    answer: (
      <>
        <p>
          Lorem ipsum dolor sit amet consectetur. Odio amet natoque tortor convallis. Bibendum
          sapien suspendisse ipsum urna malesuada elit. Bibendum vitae nibh scelerisque sed aliquam
          ullamcorper est.
        </p>
        <p className="mt-2">
          Dui et est dignissim amet dis nulla vulputate. Id aenean senectus fames lobortis dolor turpis
          eget lacinia et.
        </p>
      </>
    ),
  }))

  // split into two columns (top-to-bottom flow per column)
  const cols: Array<typeof items> = [[], []]
  items.forEach((it, idx) => {
    cols[idx % 2].push(it)
  })

  return (
    <div className="max-w-[1300px] w-full mx-auto mb-14">
      <h1 className="text-[32px] leading-2rem font-bold mb-[30px] text-center" style={{ color: colors.primary }}>
        Frequently Asked Questions
      </h1>

      {/* columns stack on small screens; become two side-by-side columns at md */}
      <div className="flex flex-col md:flex-row gap-4">
        <div className="flex-1 flex flex-col gap-4">
          {cols[0].map((it) => (
            <Accordion
              key={it.id}
              id={it.id}
              question={it.question}
              answer={it.answer}
              colors={{ primary: colors.primary, text: colors.text }}
            />
          ))}
        </div>

        <div className="flex-1 flex flex-col gap-4">
          {cols[1].map((it) => (
            <Accordion
              key={it.id}
              id={it.id}
              question={it.question}
              answer={it.answer}
              colors={{ primary: colors.primary, text: colors.text }}
            />
          ))}
        </div>
      </div>
    </div>
  )
}

export default FAQTemplate;