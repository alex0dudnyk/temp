import createMedusaClient from "@medusajs/js-sdk";

const baseUrl = process.env.NEXT_PUBLIC_MEDUSA_BACKEND_URL || "http://localhost:9000";

export const medusa = new createMedusaClient({
    baseUrl,
    auth: {
        type: "session",
    },
});

let cachedPublishableKey: string | null = null;

async function ensurePublishableKey(): Promise<string> {
    if (cachedPublishableKey) return cachedPublishableKey;
    const resp = await medusa.client.fetch("/customer/publishable-key");
    cachedPublishableKey = (resp as any)?.publishable_key as string;
    return cachedPublishableKey;
}

export async function medusaFetch<T = any>(path: string, init?: RequestInit & { headers?: Record<string, string> }): Promise<T> {
    const headers: Record<string, string> = { ...(init?.headers || {}) };
    if (!headers["x-publishable-api-key"]) {
        const key = await ensurePublishableKey();
        headers["x-publishable-api-key"] = key;
    }
    return await medusa.client.fetch<T>(path, { ...(init || {}), headers });
}
