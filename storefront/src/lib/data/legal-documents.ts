export interface LegalDocument {
  filename: string
  label: string
}

export const legalDocuments: LegalDocument[] = [
  {
    filename: "TERMS OF SERVICE.pdf",
    label: "Terms of Service",
  },
  {
    filename: "REFUND, DISPUTE & BUYER PROTECTION POLICY.pdf",
    label: "Refund, Dispute & Buyer Protection Policy",
  },
  {
    filename: "DELIVERY & FULFILMENT POLICY.pdf",
    label: "Delivery & Fulfilment Policy",
  },
  {
    filename: "RETURN & WARRANTY POLICY.pdf",
    label: "Return & Warranty Policy",
  },
  {
    filename: "PROHIBITED ITEMS & RESTRICTED ACTIVITIES POLICY.pdf",
    label: "Prohibited Items & Restricted Activities Policy",
  },
  {
    filename: "ANTI-MONEY LAUNDERING AND COUNTER-TERRORIST FINANCING (AML & CFT) STATEMENT.pdf",
    label: "AML & CFT Policy (Statement Version)",
  },
  {
    filename: "SANCTIONS & FRAUD COMPLIANCE STATEMENT.pdf",
    label: "Sanctions & Fraud Compliance Statement",
  },
  {
    filename: "PRIVACY & COOKIE POLICY (Including Exhibit 1 – Cookie Notice).pdf",
    label: "Privacy & Cookie Policy (incl. Exhibit 1 – Cookie Notice)",
  },
]

export function getDocumentUrl(filename: string): string {
  const encodedFilename = encodeURIComponent(filename)
  return `/docs/${encodedFilename}`
}
