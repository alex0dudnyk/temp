"use client"

import LocalizedClientLink from "@/modules/common/components/localized-client-link"
import { usePathname } from "next/navigation"

interface ActiveNavLinkProps {
  href: string
  children: React.ReactNode
  className?: string
}

export default function ActiveNavLink({ href, children, className = "" }: ActiveNavLinkProps) {
  const pathname = usePathname()
  
  // Remove country code from pathname if present
  const cleanPath = pathname.replace(/^\/[a-z]{2}(?=\/|$)/, '') || '/'
  
  // Check if current path matches the link
  const isActive = cleanPath === href || (href !== '/' && cleanPath.startsWith(href))
  
  
  return (
    <LocalizedClientLink 
      href={href} 
      className={`nav-link ${isActive ? 'active font-bold' : 'opacity-60 hover:opacity-100'} ${className}`}
    >
      {children}
    </LocalizedClientLink>
  )
}
