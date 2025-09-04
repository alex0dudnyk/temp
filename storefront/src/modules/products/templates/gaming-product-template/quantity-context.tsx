"use client"

import { createContext, useContext, useState, ReactNode } from "react"

interface QuantityContextType {
  selectedQuantity: number
  setSelectedQuantity: (quantity: number) => void
}

const QuantityContext = createContext<QuantityContextType | undefined>(undefined)

export function QuantityProvider({ children }: { children: ReactNode }) {
  const [selectedQuantity, setSelectedQuantity] = useState(600)

  return (
    <QuantityContext.Provider value={{ selectedQuantity, setSelectedQuantity }}>
      {children}
    </QuantityContext.Provider>
  )
}

export function useQuantity() {
  const context = useContext(QuantityContext)
  if (context === undefined) {
    throw new Error('useQuantity must be used within a QuantityProvider')
  }
  return context
}
