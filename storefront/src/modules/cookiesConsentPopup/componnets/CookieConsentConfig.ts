import type { CookieConsentConfig } from 'vanilla-cookieconsent';
import { saveUserCookieConsent, allowOnlyNecessaryCookies, getUserCookies, withdrawAllCategories } from '@/lib/cookies/consent';

/**
 * Factory that produces a CookieConsent configuration object. A custom
 * `saveConsent` handler can be injected so that the
 * library writes to our centralised consent state.
 *
 * IMPORTANT: We cannot call React hooks here because this function is used
 * outside the React render cycle. Instead, components that *are* inside the
 * render tree should pass the desired callback explicitly.
 */

const getConfig = (
  setConsent?: (cookie: any) => void,
  openInfoPopup?: () => void
): CookieConsentConfig => {
  return ({
    // root: 'body',
    autoShow: true,
    // disablePageInteraction: true,
    // hideFromBots: true,
    // mode: 'opt-in',
    // revision: 0,

    cookie: {
      name: 'cookie_consent_state',
      // domain: location.hostname,
      // path: '/',
      // sameSite: "Lax",
      expiresAfterDays: 365,
    },

    /**
     * Callback functions
     */
    onFirstConsent: ({ cookie }) => {
      console.log('onFirstConsent fired', cookie);
      
      saveUserCookieConsent();
      setConsent?.(cookie as any);
    },

    onConsent: ({ cookie }) => {
      console.log('Custom consent saved', cookie);
      saveUserCookieConsent();
      setConsent?.(cookie as any);
    },

    onChange: ({ cookie, changedCategories, changedServices }) => {
      console.log('cookie', cookie);
      console.log('onChange fired!', changedCategories, changedServices);
      saveUserCookieConsent();
      setConsent?.(cookie as any);
    },

    onModalReady: ({ modalName }) => {
      console.log('ready:', modalName);
    },

    onModalShow: ({ modalName }) => {
      console.log('visible:', modalName);
    },

    onModalHide: ({ modalName }) => {
      console.log('hidden:', modalName);
      const gpcActive = typeof navigator !== 'undefined' && (navigator as any).globalPrivacyControl === true;
      if (gpcActive) {
        const userCookies = getUserCookies();
        const categories = userCookies?.categories ?? [];
      
        categories.includes('necessary')
          ? allowOnlyNecessaryCookies()
          : withdrawAllCategories();
      
        const hasExtraCategories = categories.some((cat: string) => cat !== 'necessary');
        if (hasExtraCategories) openInfoPopup?.();
      }
    },

    // https://cookieconsent.orestbida.com/reference/configuration-reference.html#guioptions
    guiOptions: {
      consentModal: {
        layout: 'bar',
        position: 'bottom center',
        equalWeightButtons: true,
        flipButtons: false,
      },
      preferencesModal: {
        layout: 'box',
        equalWeightButtons: true,
        flipButtons: false,
      },
    },

    categories: {
      necessary: {
        enabled: true, // this category is enabled by default
        readOnly: true, // this category cannot be disabled
        // services: {
        //   test: {
        //     label: 'Test',
        //     onAccept: () => {},
        //     onReject: () => {},
        //   },
        //   test2: {
        //     label: 'Test2',
        //     onAccept: () => {},
        //     onReject: () => {},
        //   },
        // }
      },
      analytics: {},
      ads: {},
      functional: {},
    },

    language: {
      default: 'en',
      translations: {
        en: {
          consentModal: {
            title: 'We use cookies',
            description:
              'We use cookies and similar technologies to improve your experience, enhance security, and ensure compliance with applicable data-protection laws. You can manage your preferences or learn more in our Cookie Notice. Your cookie preferences will be securely stored for 12 months and can be changed at any time via the Cookie Settings link in the footer.',
            acceptAllBtn: 'Accept all',
            acceptNecessaryBtn: 'Reject all',
            showPreferencesBtn: 'Manage Individual preferences',
            // closeIconLabel: 'Reject all and close modal',
            footer: `
                <a href="/privacy-policy" target="_blank">Read Privacy & Cookie Policy</a>
            `,
          },
          preferencesModal: {
            title: 'Manage cookie preferences',
            acceptAllBtn: 'Accept all',
            acceptNecessaryBtn: 'Reject all',
            savePreferencesBtn: 'Accept current selection',
            closeIconLabel: 'Close modal',
            serviceCounterLabel: 'Service|Services',
            sections: [
              {
                title: 'Your Privacy Choices',
                description: `We use cookies and similar technologies to improve your experience, enhance security, and ensure compliance with applicable data-protection laws. You can manage your preferences or learn more in our <a href="/privacy-policy" target="_blank">Privacy & Cookie Policy</a>.
                </br>
                Your cookie preferences will be securely stored for 12 months and can be changed at any time via the Cookie Settings link in the footer.`,
              },
              {
                title: 'Strictly Necessary',
                description:
                  'These cookies are essential for the proper functioning of the website and cannot be disabled.',

                //this field will generate a toggle linked to the 'necessary' category
                linkedCategory: 'necessary',
              },
              {
                title: 'Functional / Preference',
                description:
                  'These cookies collect information about how you use our website. All of the data is anonymized and cannot be used to identify you.',
                linkedCategory: 'functional',
              },
              {
                title: 'Analytics / Performance',
                description:
                  'These cookies collect information about how you use our website. All of the data is anonymized and cannot be used to identify you.',
                linkedCategory: 'analytics',
              },
              {
                title: 'Marketing / Targeting',
                description:
                  'These cookies are used to make advertising messages more relevant to you and your interests. The intention is to display ads that are relevant and engaging for the individual user and thereby more valuable for publishers and third party advertisers.',
                linkedCategory: 'ads',
              },
              {
                description:
                  '<button type="button" class="cm__btn cm_button_withdraw_consent"><span>Withdraw consent</span></button>',
              },
              {
                title: 'More information',
                description:
                  'For more information see our <a href="/privacy-policy" target="_blank">Privacy & Cookie Policy</a> and submit a request via our <a href="/privacy-policy" target="_blank">Data Subject Request (DSAR) Form</a>.',
              },
            ],
          },
        },
      },
    },
  })
};

export default getConfig;
