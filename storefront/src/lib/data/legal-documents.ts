export interface LegalDocument {
  filename: string
  label: string
}

export const legalDocuments: Record<string, LegalDocument> = {
  terms: {
    filename: "TERMS OF SERVICE.pdf",
    label: "Terms of Service",
  },
  refund: {
    filename: "REFUND, DISPUTE & BUYER PROTECTION POLICY.pdf",
    label: "Refund, Dispute & Buyer Protection Policy",
  },
  delivery: {
    filename: "DELIVERY & FULFILMENT POLICY.pdf",
    label: "Delivery & Fulfilment Policy",
  },
  returns: {
    filename: "RETURN & WARRANTY POLICY.pdf",
    label: "Return & Warranty Policy",
  },
  prohibited: {
    filename: "PROHIBITED ITEMS & RESTRICTED ACTIVITIES POLICY.pdf",
    label: "Prohibited Items & Restricted Activities Policy",
  },
  aml: {
    filename:
      "ANTI-MONEY LAUNDERING AND COUNTER-TERRORIST FINANCING (AML & CFT) STATEMENT.pdf",
    label: "AML & CFT Policy (Statement Version)",
  },
  sanctions: {
    filename: "SANCTIONS & FRAUD COMPLIANCE STATEMENT.pdf",
    label: "Sanctions & Fraud Compliance Statement",
  },
  privacy: {
    filename:
      "PRIVACY & COOKIE POLICY (Including Exhibit 1 – Cookie Notice).pdf",
    label: "Privacy & Cookie Policy (incl. Exhibit 1 – Cookie Notice)",
  },
}

export function getDocumentByKey(key: string): LegalDocument | undefined {
  return legalDocuments[key]
}

export function getDocumentUrl(filenameOrKey: string): string {
  const doc = legalDocuments[filenameOrKey]
  const filename = doc ? doc.filename : filenameOrKey
  return `/docs/${encodeURIComponent(filename)}`
}
