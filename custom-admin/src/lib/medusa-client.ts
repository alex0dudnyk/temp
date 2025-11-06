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

export async function bootstrapPublishableKey() {
    // Отримаємо ключ по customer-сесії і реінціалізуємо SDK з ним
    // const resp = await medusa.client.fetch("/customer/publishable-key");
    const resp = { publishable_key: "pk_14306e1710174a46744130794dc640ab43946931dfe08ae7ceb3b11d63d387d9" };
    if (resp?.publishable_key) {
        addPublishableKey(resp.publishable_key);
    }
}

export async function medusaFetch<T = any>(path: string, init?: any): Promise<T> {
    return await medusa.client.fetch(path, init);
}
