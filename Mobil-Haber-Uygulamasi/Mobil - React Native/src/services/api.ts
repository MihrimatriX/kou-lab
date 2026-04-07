import { API_ENDPOINTS } from '../config/api';
import type { Haber, NotificationResponse } from '../types';

/**
 * API Servis Katmanı
 * Tüm API çağrıları buradan yapılır
 */

export const haberService = {
  /**
   * Tüm haberleri getir
   */
  async getHaberler(): Promise<Haber[]> {
    try {
      const response = await fetch(API_ENDPOINTS.JSON, {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
        },
      });

      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }

      const data: Haber[] = await response.json();
      return data;
    } catch (error) {
      console.error('Haberler getirilirken hata oluştu:', error);
      throw error;
    }
  },

  /**
   * Yeni haber bildirimi kontrolü
   */
  async checkNotification(): Promise<boolean> {
    try {
      const response = await fetch(API_ENDPOINTS.NOTIFICATION, {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
        },
      });

      if (!response.ok) {
        return false;
      }

      const data: NotificationResponse = await response.json();
      return data.bildirim === 'true';
    } catch (error) {
      console.error('Bildirim kontrolünde hata oluştu:', error);
      return false;
    }
  },

  /**
   * Haber görüntülenme sayısını artır
   */
  async incrementView(id: number): Promise<void> {
    try {
      const response = await fetch(API_ENDPOINTS.VIEW(id), {
        method: 'GET',
      });

      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }
    } catch (error) {
      console.error('Görüntülenme artırılırken hata oluştu:', error);
    }
  },

  /**
   * Haber beğenme sayısını artır
   */
  async incrementLike(id: number): Promise<void> {
    try {
      const response = await fetch(API_ENDPOINTS.LIKE(id), {
        method: 'GET',
      });

      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }
    } catch (error) {
      console.error('Beğenme artırılırken hata oluştu:', error);
    }
  },

  /**
   * Haber beğenmeme sayısını artır
   */
  async incrementDislike(id: number): Promise<void> {
    try {
      const response = await fetch(API_ENDPOINTS.DISLIKE(id), {
        method: 'GET',
      });

      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }
    } catch (error) {
      console.error('Beğenmeme artırılırken hata oluştu:', error);
    }
  },
};

