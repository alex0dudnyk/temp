import Cookies from 'js-cookie';
import getConfig from '@/modules/cookiesConsentPopup/componnets/CookieConsentConfig';

// Name for our custom simplified cookie (used by app logic)
export const COOKIE_NAME = 'cookie_consent_state';

export const saveUserCookieConsent = (): void => {
  // Ensure we have a reference to the initialized CookieConsent instance first
  if (cookieConsentInstance && typeof cookieConsentInstance.setCookieData === 'function') {

    cookieConsentInstance.setCookieData({
      value: { policy_version: '2025-11-03' },
      mode: 'update',
    });
  }
};

export const getUserCookies = (): any | null => {
  const raw = Cookies.get(COOKIE_NAME);
  return raw ? (JSON.parse(raw) as any) : null;
};

export const isConsentCookieActive = (): boolean => {
  const cookie = Cookies.get(COOKIE_NAME)
  
  if (!cookie) return false

  try {
    const data = JSON.parse(cookie)
    const date = new Date(data.lastConsentTimestamp)
    const now = new Date()
    const diffDays = (now.getTime() - date.getTime()) / (1000 * 60 * 60 * 24)
    
    return diffDays < 365 // cookie valid for 12 months
  } catch {
    return false
  }
}

// show cookies consent popup
let cookieConsentInstance: any = null;

export const showCookiesConsentPopup = async () => {
  if (typeof window === 'undefined') return;

  // if already initialized — just show
  if (cookieConsentInstance) {
    cookieConsentInstance.show();
    return;
  }

  // import library (SSR-safe)
  const CookieConsent = await import("vanilla-cookieconsent");

  // initialize only once
  cookieConsentInstance = CookieConsent;
  cookieConsentInstance.run(getConfig());
  cookieConsentInstance.show();
};

export const showPreferences = async () => {
  if (typeof window === 'undefined') return;

  // if not initialized — initialize quietly
  if (!cookieConsentInstance) {
    const CookieConsent = await import("vanilla-cookieconsent");
    cookieConsentInstance = CookieConsent;
    cookieConsentInstance.run(getConfig());
  }

  cookieConsentInstance.showPreferences();
};

export const allowOnlyNecessaryCookies = () => {
  if (cookieConsentInstance && typeof cookieConsentInstance.acceptCategory === 'function') {
    cookieConsentInstance.acceptCategory(['necessary'])
  }
}

export const withdrawAllCategories = () => {
  if (cookieConsentInstance && typeof cookieConsentInstance.acceptCategory === 'function') {
    cookieConsentInstance.acceptCategory(['necessary'])
  }
}


export const hasUserConsentFor = (
  categoriesToCheck: string[] = [],
  servicesToCheck: string[] = [],
): boolean => {
  const consent = getUserCookies();
  if (!consent) return false;

  const { categories: acceptedCats, services } = consent as {
    categories: string[];
    services: Record<string, string[]>;
  };

  let categoriesOk = true;
  let servicesOk = true;

  if (categoriesToCheck.length > 0) {
    categoriesOk = categoriesToCheck.every((cat) => acceptedCats.includes(cat));
  }

  if (servicesToCheck.length > 0) {
    servicesOk = servicesToCheck.every((srv) => {
      const catWithService = Object.entries(services).find(([, list]) => list.includes(srv));
      if (!catWithService) return false;
      const [catName] = catWithService;
      return acceptedCats.includes(catName);
    });
  }

  if (categoriesToCheck.length > 0 && servicesToCheck.length > 0) {
    return categoriesOk && servicesOk;
  }

  if (categoriesToCheck.length > 0) {
    return categoriesOk;
  }

  if (servicesToCheck.length > 0) {
    return servicesOk;
  }

  return false;
};
