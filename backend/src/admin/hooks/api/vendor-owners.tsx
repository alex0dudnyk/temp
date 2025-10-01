import { FetchError } from "@medusajs/js-sdk";
import { UseMutationOptions, UseQueryOptions, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { sdk } from "../../lib/client";
import { queryKeysFactory } from "../../lib/query-key-factory";

export const vendorOwnerQueryKey = queryKeysFactory("vendor-owners");

export const useAdminListVendorOwners = (
  sales_channel_id?: string,
  options?: UseQueryOptions<any, FetchError, any, any>
) => {
  return useQuery({
    queryKey: vendorOwnerQueryKey.list(sales_channel_id || "all"),
    queryFn: async () => {
      const res = await sdk.client.fetch("/admin/vendor-owners" + (sales_channel_id ? `?sales_channel_id=${sales_channel_id}` : ""));
      return res.json();
    },
    ...options,
  });
};

export const useAdminCreateVendorOwner = (
  options?: UseMutationOptions<any, FetchError, { email: string; password: string; sales_channel_id: string }>
) => {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (body) => sdk.client.fetch("/admin/vendor-owners", { method: "POST", body }),
    onSuccess: (...args) => {
      queryClient.invalidateQueries({ queryKey: vendorOwnerQueryKey.lists() });
      options?.onSuccess?.(...args as any);
    },
    ...options,
  });
};








