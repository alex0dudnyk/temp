"use client"

import React from "react"
import { useTheme } from "@/lib/context/theme-context"
import List from "@/modules/terms/components/list"

const TermsTemplate = () => {
  const { colors } = useTheme() || { colors: { primary: "#000000", text: "#000000" } }

  return (
    <div className="max-w-[1300px] w-full mx-auto mb-14">
      <h1
        className="text-center font-bold text-[32px] leading-8 mb-[30px]"
        style={{ color: colors.primary }}
      >
        Terms Of Service
      </h1>

      <div className="text-base flex flex-col gap-[10px]" style={{ color: colors.text }}>
        <p className="mb-[10px] font-bold">Last updated: [Date]</p>
        <p>
          Welcome to [Your Company Name] (“Company,” “we,” “our,” or “us”). These
          Terms of Service (“Terms”) govern your access to and use of our website,
          services, and products related to the purchase of in-game currency
          (“Services”). By using our Services, you agree to be bound by these
          Terms. If you do not agree, please do not use our Services.
        </p>

        <h2 className="font-bold text-2xl mt-10">1. Eligibility</h2>
        <p>By using our Services, you represent and warrant that:</p>
        <List bulletColor={colors.text}>
          <li>You are at least 18 years old or have reached the age of majority in your jurisdiction.</li>
          <li>You have the legal capacity to enter into a binding contract.</li>
          <li>Your use of the Services does not violate any applicable laws or regulations</li>
        </List>

        <h2 className="font-bold text-2xl mt-10">2. Services Provided</h2>
        <p>We provide digital products, including but not limited to in-game currency and related items for supported games.</p>
        <p>Our Services are not affiliated with or endorsed by the publishers or developers of the games in which the currency is used.</p>
        <p>You understand that all transactions are final, and digital products are delivered as-is.</p>

        <h2 className="font-bold text-2xl mt-10">3. User Accounts</h2>
        <p>To access certain features, you may need to create an account. You agree to:</p>
        <List bulletColor={colors.text}>
          <li>Provide accurate and complete information.</li>
          <li>Keep your login credentials secure.</li>
          <li>Be responsible for all activity under your account.</li>
        </List>

        <h2 className="font-bold text-2xl mt-10">4. Payments</h2>
        <p>All prices are listed in [currency]</p>
        <p>Payments must be made using the methods provided at checkout.</p>
        <p>You agree that all purchases are final and non-refundable unless required by law.</p>

        <h2 className="font-bold text-2xl mt-10">5. Delivery</h2>
        <p>Delivery of in-game currency or items may take up to [time frame] after payment confirmation.</p>
        <p>You are responsible for providing correct in-game account information for delivery.</p>
        <p>We are not responsible for failed deliveries due to incorrect information provided by you.</p>

        <h2 className="font-bold text-2xl mt-10">6. Prohibited Uses</h2>
        <p>You agree not to:</p>
        <List bulletColor={colors.text}>
          <li>Use our Services for any unlawful purpose.</li>
          <li>Resell or redistribute purchased products without authorization.</li>
          <li>Engage in fraud, chargebacks, or abusive behavior.</li>
        </List>

        <h2 className="font-bold text-2xl mt-10">7. Intellectual Property</h2>
        <p>All content on our website, including logos, graphics, and text, is owned by us and protected by copyright and intellectual property laws. You may not use, copy, or distribute such content without our prior written consent.</p>

        <h2 className="font-bold text-2xl mt-10">8. Disclaimer of Warranties</h2>
        <p>Our Services are provided “as is” and “as available.” We make no warranties, express or implied, regarding the Services, including their availability, reliability, or suitability for a particular purpose.</p>

        <h2 className="font-bold text-2xl mt-10">9. Limitation of Liability</h2>
        <p>To the fullest extent permitted by law, we shall not be liable for any damages, including but not limited to loss of data, loss of profits, or interruption of business, arising from your use of our Services.</p>

        <h2 className="font-bold text-2xl mt-10">10. Termination</h2>
        <p>We may suspend or terminate your account and access to Services at our sole discretion, without prior notice, if you violate these Terms.</p>

        <h2 className="font-bold text-2xl mt-10">11. Governing Law</h2>
        <p>These Terms shall be governed by and construed under the laws of [Jurisdiction]. Any disputes shall be resolved in the courts of [Jurisdiction].</p>

        <h2 className="font-bold text-2xl mt-10">12. Changes to Terms</h2>
        <p>We reserve the right to update or modify these Terms at any time. Any changes will be posted on this page with an updated “Last updated” date. Continued use of the Services after changes indicates acceptance of the new Terms.</p>

        <h2 className="font-bold text-2xl mt-10">13. Contact Us</h2>
        <p>If you have any questions about these Terms, please contact us at:</p>
        <List bulletColor={colors.text}>
          <li>[Your Company Name]</li>
          <li>Email: [Your Contact Email]</li>
          <li>Phone: [Your Phone Number]</li>
        </List>
      </div>
    </div>
  )
}

export default TermsTemplate
