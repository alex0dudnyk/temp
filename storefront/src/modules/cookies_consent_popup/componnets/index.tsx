"use client";

import { useEffect } from "react";
import "vanilla-cookieconsent/dist/cookieconsent.css";
import "./cookiePopupStyles.css";
import getConfig from "./CookieConsentConfig";
import { useCookieConsent } from "@/lib/context/cookie-context";
import { isConsentCookieActive } from "@/lib/cookies/consent";

let cookieConsentInstance: any = null;

const ResetCookieConsent = async () => {
  if (typeof window === "undefined") return;
  const CookieConsent = cookieConsentInstance || (cookieConsentInstance = await import("vanilla-cookieconsent"));
  CookieConsent.reset(true);
  CookieConsent.run(getConfig());
};

const CookieConsentComponent = () => {
  const { consent, setConsent } = useCookieConsent();

  useEffect(() => {
    const initCookieConsent = async () => {
      if (typeof window === "undefined") return;
      const gpcActive = typeof navigator !== 'undefined' && (navigator as any).globalPrivacyControl === true;
      const CookieConsent = cookieConsentInstance || (cookieConsentInstance = await import("vanilla-cookieconsent"));
      const config = getConfig(setConsent);
      if (gpcActive) {
        (config as any).autoShow = false;
      }

      CookieConsent.run(config);

      // Show popup if user hasn't made a choice yet
      const shouldShow = !(consent && isConsentCookieActive());
      if (shouldShow && typeof CookieConsent.show === "function") {
        CookieConsent.show();
      }
    };

    initCookieConsent();
  }, [consent, setConsent]);

  const handleShowPreferences = async () => {
    const CookieConsent = cookieConsentInstance || (cookieConsentInstance = await import("vanilla-cookieconsent"));
    CookieConsent.showPreferences();
  };

  return (
    <div>
      <button type="button" onClick={handleShowPreferences}>
        Manage cookie preferences
      </button>

      <button type="button" onClick={() => ResetCookieConsent()}>
        Reset cookie consent
      </button>

      <button type="button" data-cc="accept-necessary">
        Reject all categories
      </button>
    </div>
  );
};

export default CookieConsentComponent;
