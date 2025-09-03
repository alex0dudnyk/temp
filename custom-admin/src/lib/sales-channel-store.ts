'use client';

import { AdminUserResponse } from '@medusajs/types';
import userSalesChannelMappingData from '../../data/user-sales-channel-mapping.json';
import { medusa } from './medusa-client';

export interface UserSalesChannelData {
  sales_channel_id: string;
  commission_percentage: number;
}

export interface UserSalesChannelMapping {
  [userEmail: string]: UserSalesChannelData;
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

      const salesChannelData = this.userSalesChannelMapping[this.currentUser.email];
      this.currentSalesChannelId = salesChannelData?.sales_channel_id || null;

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

  addUserSalesChannelMapping(userEmail: string, salesChannelData: UserSalesChannelData) {
    this.userSalesChannelMapping[userEmail] = salesChannelData;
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

  async getCurrentUserCommissionPercentage(): Promise<number | null> {
    try {
      if (!this.currentUser) {
        await this.getCurrentUser();
      }

      if (!this.currentUser?.email) {
        console.warn('Current user has no email');
        return null;
      }

      const salesChannelData = this.userSalesChannelMapping[this.currentUser.email];
      return salesChannelData?.commission_percentage || null;
    } catch (error) {
      console.error('Error getting commission percentage:', error);
      return null;
    }
  }

  // Calculate commission amount from order total
  calculateCommission(orderTotal: number, commissionPercentage: number): number {
    const commission = (orderTotal * commissionPercentage) / 100;
    return Math.round(commission * 100) / 100; // Round to 2 decimal places
  }

  async hasAccessToSalesChannel(salesChannelId: string): Promise<boolean> {
    const currentSalesChannelId = await this.getCurrentUserSalesChannelId();
    return currentSalesChannelId === salesChannelId;
  }
}

export const salesChannelStore = new SalesChannelStore();
