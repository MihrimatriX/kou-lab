/**
 * API Yapılandırma Dosyası
 * Sunucu URL'ini buradan yönetin
 */

// Adres koda yazılmaz: derleme/başlatma sırasında EXPO_PUBLIC_API_URL ortam
// değişkeninden (ya da .env dosyasından) okunur. Varsayılan 10.0.2.2, Android
// emülatöründe bilgisayarın kendisidir. Aynı değeri app.config.js de okur ve
// şifresiz HTTP'ye yalnızca bu sunucu için izin verir.
export const API_BASE_URL = (
  process.env.EXPO_PUBLIC_API_URL || 'http://10.0.2.2:8000'
).replace(/\/+$/, '');

export const API_ENDPOINTS = {
  JSON: `${API_BASE_URL}/json.php?json`,
  NOTIFICATION: `${API_BASE_URL}/json.php?notification`,
  VIEW: (id: number) => `${API_BASE_URL}/json.php?view&id=${id}`,
  LIKE: (id: number) => `${API_BASE_URL}/json.php?like&id=${id}`,
  DISLIKE: (id: number) => `${API_BASE_URL}/json.php?dislike&id=${id}`,
} as const;


/**
 * Haber görselinin adresi. Uygulama API sunucusu dışında şifresiz HTTP'ye izin
 * vermediği için http:// görseller https:// ile istenir.
 */
export const resimAdresi = (adres: string): string =>
  adres.startsWith(API_BASE_URL) ? adres : adres.replace(/^http:\/\//i, 'https://');
