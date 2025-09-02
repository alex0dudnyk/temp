'use client';

import { AdminUserResponse } from '@medusajs/types';
import userSalesChannelMappingData from '../../data/user-sales-channel-mapping.json';
import { medusa } from './medusa-client';

export interface UserSalesChannelMapping {
  [userEmail: string]: string; // sales_channel_id
}

const DEFAULT_USER_SALES_CHANNEL_MAPPING: UserSalesChannelMapping = userSalesChannelMappingData;

class SalesChannelStore {
  private userSalesChannelMapping: UserSalesChannelMapping = DEFAULT_USER_SALES_CHANNEL_MAPPING;
  private currentUser: AdminUserResponse['user'] | null = null;
  private currentSalesChannelId: string | null = null;

  async getCurrentUser(): Promise<AdminUserResponse['user']> {
    try {
      const { user } = await medusa.admin.user.me();
      this.currentUser = user;
      return user;
    } catch (error) {
      console.error('Error fetching current user:', error);
      throw error;
    }
  }

  async getCurrentUserSalesChannelId(): Promise<string | null> {
    try {
      if (!this.currentUser) {
        await this.getCurrentUser();
      }

      if (!this.currentUser?.email) {
        console.warn('Current user has no email');
        return null;
      }

      const salesChannelId = this.userSalesChannelMapping[this.currentUser.email];
      this.currentSalesChannelId = salesChannelId || null;

      return this.currentSalesChannelId;
    } catch (error) {
      console.error('Error getting sales channel ID:', error);
      return null;
    }
  }

  updateUserSalesChannelMapping(mapping: UserSalesChannelMapping) {
    this.userSalesChannelMapping = { ...this.userSalesChannelMapping, ...mapping };
  }

  getUserSalesChannelMapping(): UserSalesChannelMapping {
    return { ...this.userSalesChannelMapping };
  }

  addUserSalesChannelMapping(userEmail: string, salesChannelId: string) {
    this.userSalesChannelMapping[userEmail] = salesChannelId;
  }

  removeUserSalesChannelMapping(userEmail: string) {
    delete this.userSalesChannelMapping[userEmail];
  }

  getCurrentSalesChannelId(): string | null {
    return this.currentSalesChannelId;
  }

  clearCache() {
    this.currentUser = null;
    this.currentSalesChannelId = null;
  }

  async hasAccessToSalesChannel(salesChannelId: string): Promise<boolean> {
    const currentSalesChannelId = await this.getCurrentUserSalesChannelId();
    return currentSalesChannelId === salesChannelId;
  }
}

export const salesChannelStore = new SalesChannelStore();
