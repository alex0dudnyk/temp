"use client"

import React from "react"
import { useTheme } from "@/lib/context/theme-context"

const AboutTemplate = () => {
  const { colors } = useTheme() || { colors: { primary: "#000000" } };

  return (
    <div className="max-w-[40rem] w-full mx-auto">
      <h1 className="text-center font-bold text-[32px] leading-8" style={{ color: colors.primary }}>About us</h1>
    </div>
  )
}

export default AboutTemplate