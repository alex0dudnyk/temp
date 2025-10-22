"use client"

import React from "react"
import { useTheme } from "@/lib/context/theme-context"
import List from "@/modules/terms/components/list"

const PolicyTemplate = () => {
  const { colors } = useTheme() || { colors: { primary: "#000000", text: "#000000" } }

  return (
    <div className="max-w-[1300px] w-full mx-auto mb-14">
      <h1
        className="text-center font-bold text-[32px] leading-8 mb-[30px]"
        style={{ color: colors.primary }}
      >
        Privacy Policy
      </h1>

      <div className="text-base flex flex-col gap-[10px]" style={{ color: colors.text }}>
        <p className="mb-[10px] font-bold">Last updated: [Date]</p>
        <p>
          At [Your Company Name] (“Company,” “we,” “our,” or “us”), your privacy is important to us. This Privacy Policy explains how we collect, use, and protect your personal information when you use our website and services (“Services”).
        </p>
        <p>
          By using our Services, you agree to the collection and use of information in accordance with this Privacy Policy.
        </p>

        <h2 className="font-bold text-2xl mt-10">1. Information We Collect</h2>
        <p>We may collect the following types of information:</p>
        <h3 className="font-bold">1.1 Personal Information</h3>
        <List bulletColor={colors.text}>
          <li>Name</li>
          <li>Email address</li>
          <li>Payment information (processed securely through third-party providers)</li>
          <li>In-game account details required for delivery of purchased items</li>
        </List>
        <h3 className="font-bold">1.2 Non-Personal Information</h3>
        <List bulletColor={colors.text}>
          <li>IP address</li>
          <li>Browser type and version</li>
          <li>Device information</li>
          <li>Usage data (pages visited, time spent, etc.)</li>
        </List>

        <h2 className="font-bold text-2xl mt-10">2. How We Use Your Information</h2>
        <p>We use the information we collect to:</p>
        <List bulletColor={colors.text}>
          <li>Process and deliver your orders</li>
          <li>Provide customer support</li>
          <li>Improve and personalize our Services</li>
          <li>Prevent fraud and unauthorized transactions</li>
          <li>Comply with legal obligations</li>
        </List>

        <h2 className="font-bold text-2xl mt-10">3. Cookies and Tracking Technologies</h2>
        <p>Our website may use cookies and similar technologies to:</p>
        <List bulletColor={colors.text}>
          <li>Enhance user experience</li>
          <li>Analyze site traffic</li>
          <li>Remember your preferences</li>
        </List>
        <p>You can disable cookies in your browser settings, but some parts of the website may not function properly without them.</p>

        <h2 className="font-bold text-2xl mt-10">4. Data Sharing and Disclosure</h2>
        <p>We do not sell or rent your personal information to third parties. We may share information in the following cases:</p>
        <List bulletColor={colors.text}>
          <li>With service providers (e.g., payment processors, delivery systems)</li>
          <li>To comply with legal requirements or respond to lawful requests</li>
          <li>To protect our rights, property, or safety</li>
        </List>

        <h2 className="font-bold text-2xl mt-10">5. Data Security</h2>
        <p>We implement reasonable security measures to protect your personal information. However, no method of transmission over the Internet or method of electronic storage is 100% secure, and we cannot guarantee absolute security.</p>

        <h2 className="font-bold text-2xl mt-10">6. Data Retention</h2>
        <p>We will retain your personal information only for as long as necessary to fulfill the purposes outlined in this Privacy Policy, unless a longer retention period is required by law.</p>

        <h2 className="font-bold text-2xl mt-10">7. Your Rights</h2>
        <p>Depending on your jurisdiction, you may have the right to:</p>
        <List bulletColor={colors.text}>
          <li>Access, update, or delete your personal information</li>
          <li>Request restriction or objection to certain processing</li>
          <li>Request data portability</li>
        </List>
        <p>To exercise these rights, please contact us using the details below.</p>

        <h2 className="font-bold text-2xl mt-10">8. Children’s Privacy</h2>
        <p>Our Services are not directed to individuals under the age of 13 (or the minimum legal age in your jurisdiction). We do not knowingly collect personal information from children. If we become aware that we have collected such information, we will delete it immediately.</p>

        <h2 className="font-bold text-2xl mt-10">9. International Data Transfers</h2>
        <p>If you access our Services from outside [Jurisdiction], your information may be transferred and processed in countries with different data protection laws than your own.</p>

        <h2 className="font-bold text-2xl mt-10">10. Changes to This Privacy Policy</h2>
        <p>We may update this Privacy Policy from time to time. Changes will be posted on this page with the updated “Last updated” date. Continued use of our Services after changes indicates acceptance of the revised policy.</p>

        <h2 className="font-bold text-2xl mt-10">11. Contact Us</h2>
        <p>If you have any questions or concerns about this Privacy Policy, please contact us at:</p>
        <List bulletColor={colors.text}>
          <li>[Your Company Name]</li>
          <li>Email: [Your Contact Email]</li>
          <li>Phone: [Your Phone Number]</li>
        </List>
      </div>
    </div>
  )
}

export default PolicyTemplate
