'use client';

import { salesChannelStore } from '@/lib/sales-channel-store';
import { AdminUserResponse } from '@medusajs/types';
import { useEffect, useState } from 'react';

interface UseSalesChannelReturn {
  currentUser: AdminUserResponse['user'] | null;
  salesChannelId: string | null;
  loading: boolean;
  error: string | null;
  refetch: () => Promise<void>;
}

export function useSalesChannel(): UseSalesChannelReturn {
  const [currentUser, setCurrentUser] = useState<AdminUserResponse['user'] | null>(null);
  const [salesChannelId, setSalesChannelId] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchData = async () => {
    try {
      setLoading(true);
      setError(null);

      const user = await salesChannelStore.getCurrentUser();
      setCurrentUser(user);

      const channelId = await salesChannelStore.getCurrentUserSalesChannelId();
      setSalesChannelId(channelId);
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : 'Failed to fetch sales channel data';
      setError(errorMessage);
      console.error('Error in useSalesChannel:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchData();
  }, []);

  const refetch = async () => {
    await fetchData();
  };

  return {
    currentUser,
    salesChannelId,
    loading,
    error,
    refetch,
  };
}
