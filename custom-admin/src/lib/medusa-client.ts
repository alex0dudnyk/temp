import createMedusaClient from "@medusajs/js-sdk";

const baseUrl = process.env.NEXT_PUBLIC_MEDUSA_BACKEND_URL || "http://localhost:9000";

export const medusa = new createMedusaClient({
    baseUrl,
    auth: {
        type: "session",
    },
});
