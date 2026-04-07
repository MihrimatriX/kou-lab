/**
 * API Yapılandırma Dosyası
 * Sunucu URL'ini buradan yönetin
 */

// TODO: Kendi sunucu IP adresinizi buraya yazın
// Örnek: 'http://192.168.1.100/haber' veya 'http://localhost/haber'

// __DEV__ Expo tarafından otomatik olarak tanımlanır
declare const __DEV__: boolean;

export const API_BASE_URL =
  typeof __DEV__ !== 'undefined' && __DEV__
    ? 'http://192.168.43.25/haber' // Development ortamı
    : 'https://your-server.com/haber'; // Production ortamı

export const API_ENDPOINTS = {
  JSON: `${API_BASE_URL}/json.php?json`,
  NOTIFICATION: `${API_BASE_URL}/json.php?notification`,
  VIEW: (id: number) => `${API_BASE_URL}/json.php?view&id=${id}`,
  LIKE: (id: number) => `${API_BASE_URL}/json.php?like&id=${id}`,
  DISLIKE: (id: number) => `${API_BASE_URL}/json.php?dislike&id=${id}`,
} as const;

