/**
 * Uygulama genelinde kullanılan tip tanımlamaları
 */

export interface Haber {
  id: number;
  Resim: string;
  Baslik: string;
  Icerik: string;
  Tur: string;
  Tarih: string;
  Begenme: number;
  Begenmeme: number;
  Goruntulenme: number;
  ButonKontrol: number;
  BildirimKontrol: number;
}

export interface NotificationResponse {
  bildirim: string;
}

export type Kategori = '1' | 'Gundem' | 'Spor' | 'Egitim' | 'Ekonomi';

export interface NavigationParamList {
  Home: undefined;
  News: {
    haber: Haber;
  };
  Category: {
    kategori: Kategori;
  };
}

