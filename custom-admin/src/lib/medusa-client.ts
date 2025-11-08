import createMedusaClient from "@medusajs/js-sdk";

const baseUrl = process.env.NEXT_PUBLIC_MEDUSA_BACKEND_URL || "http://localhost:9000";

export let medusa = null;

initMedusa();

export const addPublishableKey = (key: string) => {
    initMedusa(key);
}

function initMedusa(publishableKey?: string) {
    medusa = new createMedusaClient({
        baseUrl,
        auth: {
            type: "session",
            fetchCredentials: "include",
        },
        ...(publishableKey ? { publishableKey } : {}),
    });
}

// Helper для отримання publishable key з cookie на client-side
function getPublishableKeyFromCookie(): string | null {
    if (typeof document === 'undefined') return null;

    const cookies = document.cookie.split(';');
    const publishableKeyCookie = cookies.find(c => c.trim().startsWith('_medusa_publishable_key='));

    if (publishableKeyCookie) {
        return publishableKeyCookie.split('=')[1];
    }

    return null;
}

export async function medusaFetch<T = any>(path: string, init?: any): Promise<T> {
    // Читаємо publishable key з cookie (він доступний з client-side)
    const publishableKey = getPublishableKeyFromCookie();

    const headers = {
        ...(init?.headers || {}),
        ...(publishableKey ? { "x-publishable-api-key": publishableKey } : {}),
    };

    return await medusa.client.fetch(path, {
        ...init,
        headers,
    });
}
