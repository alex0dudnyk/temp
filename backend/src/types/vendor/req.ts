import { AuthenticatedMedusaRequest } from "@medusajs/framework";

export interface AuthenticatedMedusaRequestWithSalesChannelId extends AuthenticatedMedusaRequest {
  salesChannelId: string;
}
