import { AuthenticatedMedusaRequest } from "@medusajs/framework";

export interface AuthenticatedMedusaRequestWithSalesChannelId<T = unknown> extends AuthenticatedMedusaRequest<T> {
  salesChannelId: string;
}
