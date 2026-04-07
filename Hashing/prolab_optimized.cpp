// Optimize Edilmis Hash Tablosu Uygulamasi
// Modern C++ standartlarina uygun, grafik bagimliliklari kaldirilmis versiyon

#include <cstdlib>
#include <ctime>
#include <cstdio>
#include <cstring>
#include <iostream>
#include <fstream>
#include <iomanip>
#include <string>
#include <vector>
#include <algorithm>
#include <locale>
#include <Windows.h>

using namespace std;

// Windows konsol kod sayfasini ayarla (Turkce karakter destegi)
void konsolAyarla() {
#ifdef _WIN32
    SetConsoleOutputCP(65001); // UTF-8
    SetConsoleCP(65001);
    system("chcp 65001 >nul 2>&1");
#endif
}

// Sabitler
const int MAX_KAYIT = 500;
const int LINEER_YOKLAMA_BOYUT = 631;
const int AYRIK_TASMA_BOYUT = 501;
const int AYRIK_TASMA_BASLA = 501;
const int MAX_YONTEM = 7;

// Performans sayaçları
struct PerformansSayaclari {
    int lyBkSay = 0;      // Lineer Yoklama Bölen Kalan
    int lyKatSay = 0;     // Lineer Yoklama Katlama
    int lyKortSay = 0;    // Lineer Yoklama Kare Ortası
    int atBkSay = 0;      // Ayrık Taşma Bölen Kalan
    int atKatSay = 0;     // Ayrık Taşma Katlama
    int atKortSay = 0;    // Ayrık Taşma Kare Ortası
    int lineerSay = 0;    // Lineer Arama
};

PerformansSayaclari performans;

// Kayıt yapısı
struct Kayit {
    string adSoyad;
    int numara;
    int bagilAdr;
    
    Kayit() : numara(0), bagilAdr(0) {}
};

// Hash fonksiyonları
class HashFonksiyonlari {
public:
    static int bolenKalan(int numara, const string& cakismaTipi) {
        if (cakismaTipi == "lineerYoklama") {
            return numara % LINEER_YOKLAMA_BOYUT;
        } else if (cakismaTipi == "ayrikTasma") {
            return numara % AYRIK_TASMA_BOYUT;
        }
        return 0;
    }

    static int katlama(int numara, const string& cakismaTipi) {
        int dizi[9] = {0};
        int tempNumara = numara;
        
        // Numarayı diziye çevir
        for (int i = 8; tempNumara != 0 && i >= 0; i--) {
            dizi[i] = tempNumara % 10;
            tempNumara /= 10;
        }
        
        // 3'er 3'er katlama
        int son[3] = {0}, orta = 202, bas[3] = {0};
        
        for (int i = 8; i > 5; i--) {
            son[8 - i] = dizi[i];
        }
        
        for (int i = 2; i >= 0; i--) {
            bas[2 - i] = dizi[i];
        }
        
        int sonSayi = son[0] * 100 + son[1] * 10 + son[2];
        int basSayi = bas[0] * 100 + bas[1] * 10 + bas[2];
        int bglAdres = sonSayi + basSayi + orta;
        
        if (bglAdres > 999) {
            bglAdres %= 1000;
        }
        
        if (cakismaTipi == "lineerYoklama") {
            return bglAdres % LINEER_YOKLAMA_BOYUT;
        } else {
            return bglAdres % AYRIK_TASMA_BOYUT;
        }
    }

    static int kareOrtasi(int numara, const string& cakismaTipi) {
        unsigned long long kare = static_cast<unsigned long long>(numara);
        kare *= kare;
        
        int dizi[17] = {0};
        unsigned long long tempKare = kare;
        
        for (int i = 16; tempKare != 0 && i >= 0; i--) {
            dizi[i] = tempKare % 10;
            tempKare /= 10;
        }
        
        int kareOrt[3];
        for (int i = 7; i < 10; i++) {
            kareOrt[i - 7] = dizi[i];
        }
        
        int bglAdres = kareOrt[0] * 100 + kareOrt[1] * 10 + kareOrt[2];
        
        if (cakismaTipi == "ayrikTasma") {
            return bglAdres % AYRIK_TASMA_BOYUT;
        } else if (cakismaTipi == "lineerYoklama") {
            return bglAdres % LINEER_YOKLAMA_BOYUT;
        }
        return 0;
    }
};

// Numarayı dizi formatından integer'a çevir
int diziToIntNumara(const int numaraDizi[], int boyut) {
    int sonuc = 0;
    for (int i = 0; i < boyut; i++) {
        sonuc = sonuc * 10 + numaraDizi[i];
    }
    return sonuc;
}

// Numara üretimi
static int sayac = 0;
int numara[9] = {1, 1, 0, 2, 0, 2, 0, 0, 0};

int NumaraUret() {
    sayac++;
    if (sayac < 100) {
        numara[8] = sayac % 10;
        numara[7] = sayac / 10;
    } else if (sayac >= 100 && sayac < 101) {
        numara[6] = 1;
        numara[7] = 0;
        numara[8] = (sayac % 10) + 1;
    } else {
        numara[1]++;
        sayac = 1;
        numara[6] = 0;
        numara[7] = 0;
        numara[8] = 1;
    }
    return diziToIntNumara(numara, 9);
}

// Rastgele isim üretimi
string RasgeleIsimUret() {
    int AdUzunluk = 2 + rand() % 6;
    int SoyadUzunluk = 5 + rand() % 6;
    
    string KuckHarf = "abcdefghijklmnopqrstuvwxyz";
    string BykHarf = "ABCDEFGHIJKLMOPRSTUVWXYZ";
    string isim;
    
    // İsim
    isim += BykHarf[rand() % BykHarf.length()];
    for (int i = 1; i < AdUzunluk; i++) {
        isim += KuckHarf[rand() % KuckHarf.length()];
    }
    
    isim += " ";
    
    // Soyisim
    isim += BykHarf[rand() % BykHarf.length()];
    for (int i = 1; i < SoyadUzunluk; i++) {
        isim += KuckHarf[rand() % KuckHarf.length()];
    }
    
    return isim;
}

// Ana kayıt dosyası oluşturma
void anaKayitDosyasi(vector<Kayit>& anaKayit) {
    vector<int> numaraHavuzu(800);
    for (int i = 0; i < 800; i++) {
        numaraHavuzu[i] = NumaraUret();
        performans.lineerSay += 3;
    }
    performans.lineerSay++;
    
    vector<bool> numaraBayrak(800, false);
    performans.lineerSay++;
    
    int k = 0;
    while (k < MAX_KAYIT) {
        performans.lineerSay++;
        int rast = rand() % 800;
        performans.lineerSay++;
        
        if (!numaraBayrak[rast]) {
            performans.lineerSay += 2;
            anaKayit[k].numara = numaraHavuzu[rast];
            performans.lineerSay++;
            numaraBayrak[rast] = true;
            k++;
        } else {
            performans.lineerSay++;
        }
    }
    
    for (int i = 0; i < MAX_KAYIT; i++) {
        anaKayit[i].adSoyad = RasgeleIsimUret();
        performans.lineerSay += 3;
    }
    
    ofstream kayit("Kayit.txt");
    if (kayit.is_open()) {
        kayit << setw(5) << "Numara" << setw(20) << "Ad Soyad" << endl;
        for (int i = 0; i < MAX_KAYIT; i++) {
            kayit << setw(5) << anaKayit[i].numara << setw(20) << anaKayit[i].adSoyad << endl;
            performans.lineerSay += 3;
        }
        kayit.close();
    }
    performans.lineerSay += 2;
}

// Lineer Yoklama - Bölen Kalan
class LineerYoklamaBolenKalan {
private:
    vector<bool> bayrak;
    vector<Kayit> kayitlar;
    
public:
    LineerYoklamaBolenKalan() : bayrak(LINEER_YOKLAMA_BOYUT, false), kayitlar(LINEER_YOKLAMA_BOYUT) {}
    
    void kaydet(const vector<Kayit>& kayitlar) {
        for (const auto& kayit : kayitlar) {
            performans.lyBkSay++;
            int bglAdres = HashFonksiyonlari::bolenKalan(kayit.numara, "lineerYoklama");
            performans.lyBkSay++;
            int evAdres = bglAdres;
            performans.lyBkSay++;
            
            while (this->bayrak[bglAdres]) {
                performans.lyBkSay++;
                bglAdres++;
                performans.lyBkSay++;
                
                if (bglAdres > LINEER_YOKLAMA_BOYUT - 1) {
                    performans.lyBkSay++;
                    bglAdres = 0;
                    performans.lyBkSay++;
                }
                
                if (bglAdres == evAdres) {
                    performans.lyBkSay++;
                    cout << "Dosya Doldu!" << endl;
                    performans.lyBkSay++;
                    break;
                }
            }
            
            if (!this->bayrak[bglAdres]) {
                performans.lyBkSay++;
                this->bayrak[bglAdres] = true;
                performans.lyBkSay++;
                this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                performans.lyBkSay++;
                this->kayitlar[bglAdres].numara = kayit.numara;
                performans.lyBkSay++;
                this->kayitlar[bglAdres].bagilAdr = bglAdres;
                performans.lyBkSay++;
            }
            
            performans.lyBkSay++;
        }
        
        dosyayaYaz("lineerYoklamaBolenKalan.txt");
    }
    
    int ara(const vector<Kayit>& kayitlar) {
        int ogrSay = 0;
        
        for (const auto& kayit : kayitlar) {
            performans.lyBkSay += 2;
            int bglAdres = HashFonksiyonlari::bolenKalan(kayit.numara, "lineerYoklama");
            performans.lyBkSay++;
            int evAdres = bglAdres;
            performans.lyBkSay++;
            
            bool bulundu = false;
            while (!bulundu) {
                performans.lyBkSay++;
                if (!bayrak[bglAdres]) {
                    performans.lyBkSay++;
                    cout << "Kayit Dosyada Degil!" << endl;
                    performans.lyBkSay++;
                    break;
                } else {
                    performans.lyBkSay++;
                    if (this->kayitlar[bglAdres].numara == kayit.numara) {
                        performans.lyBkSay++;
                        ogrSay++;
                        performans.lyBkSay++;
                        cout << ogrSay << ". " << this->kayitlar[bglAdres].numara 
                             << " " << this->kayitlar[bglAdres].adSoyad << endl;
                        performans.lyBkSay++;
                        bulundu = true;
                    } else {
                        performans.lyBkSay++;
                        bglAdres++;
                        performans.lyBkSay++;
                        
                        if (bglAdres > LINEER_YOKLAMA_BOYUT - 1) {
                            performans.lyBkSay++;
                            bglAdres = 0;
                            performans.lyBkSay++;
                        }
                        
                        if (bglAdres == evAdres) {
                            performans.lyBkSay++;
                            cout << "Kayit Dosyada Degil!" << endl;
                            performans.lyBkSay++;
                            break;
                        }
                    }
                }
            }
        }
        
        return ++performans.lyBkSay;
    }
    
private:
    void dosyayaYaz(const string& dosyaAdi) {
        ofstream dosya(dosyaAdi);
        performans.lyBkSay++;
        if (dosya.is_open()) {
            dosya << setw(5) << "Bagil Adres" << setw(14) << "Numara" << setw(20) << "Ad Soyad" << endl;
            performans.lyBkSay++;
            
            for (int i = 0; i < LINEER_YOKLAMA_BOYUT; i++) {
                performans.lyBkSay += 2;
                if (bayrak[i]) {
                    performans.lyBkSay++;
                    dosya << setw(7) << kayitlar[i].bagilAdr 
                          << setw(20) << kayitlar[i].numara 
                          << setw(20) << kayitlar[i].adSoyad << endl;
                    performans.lyBkSay++;
                } else {
                    performans.lyBkSay++;
                    dosya << setw(7) << i << setw(20) << " " << setw(20) << "" << endl;
                    performans.lyBkSay++;
                }
            }
            dosya.close();
        }
    }
};

// Lineer Yoklama - Katlama
class LineerYoklamaKatlama {
private:
    vector<bool> bayrak;
    vector<Kayit> kayitlar;
    
public:
    LineerYoklamaKatlama() : bayrak(LINEER_YOKLAMA_BOYUT, false), kayitlar(LINEER_YOKLAMA_BOYUT) {}
    
    void kaydet(const vector<Kayit>& kayitlar) {
        for (const auto& kayit : kayitlar) {
            performans.lyKatSay++;
            int bglAdres = HashFonksiyonlari::katlama(kayit.numara, "lineerYoklama");
            performans.lyKatSay++;
            int evAdres = bglAdres;
            performans.lyKatSay++;
            
            while (this->bayrak[bglAdres]) {
                performans.lyKatSay++;
                bglAdres++;
                performans.lyKatSay++;
                
                if (bglAdres > LINEER_YOKLAMA_BOYUT - 1) {
                    performans.lyKatSay++;
                    bglAdres = 0;
                    performans.lyKatSay++;
                }
                
                if (bglAdres == evAdres) {
                    performans.lyKatSay++;
                    cout << "Dosya Doldu!" << endl;
                    performans.lyKatSay++;
                    break;
                }
            }
            
            if (!this->bayrak[bglAdres]) {
                performans.lyKatSay++;
                this->bayrak[bglAdres] = true;
                performans.lyKatSay++;
                this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                performans.lyKatSay++;
                this->kayitlar[bglAdres].numara = kayit.numara;
                performans.lyKatSay++;
                this->kayitlar[bglAdres].bagilAdr = bglAdres;
                performans.lyKatSay++;
            }
            
            performans.lyKatSay++;
        }
        
        dosyayaYaz("lineerYoklamaKatlama.txt");
    }
    
    int ara(const vector<Kayit>& kayitlar) {
        int ogrSay = 0;
        
        for (const auto& kayit : kayitlar) {
            performans.lyKatSay += 2;
            int bglAdres = HashFonksiyonlari::katlama(kayit.numara, "lineerYoklama");
            performans.lyKatSay++;
            int evAdres = bglAdres;
            performans.lyKatSay++;
            
            bool bulundu = false;
            while (!bulundu) {
                performans.lyKatSay++;
                if (!bayrak[bglAdres]) {
                    performans.lyKatSay++;
                    cout << "Kayit Dosyada Degil!" << endl;
                    performans.lyKatSay++;
                    break;
                } else {
                    performans.lyKatSay++;
                    if (this->kayitlar[bglAdres].numara == kayit.numara) {
                        performans.lyKatSay++;
                        ogrSay++;
                        performans.lyKatSay++;
                        cout << ogrSay << ". " << this->kayitlar[bglAdres].numara 
                             << " " << this->kayitlar[bglAdres].adSoyad << endl;
                        performans.lyKatSay++;
                        bulundu = true;
                    } else {
                        performans.lyKatSay++;
                        bglAdres++;
                        performans.lyKatSay++;
                        
                        if (bglAdres > LINEER_YOKLAMA_BOYUT - 1) {
                            performans.lyKatSay++;
                            bglAdres = 0;
                            performans.lyKatSay++;
                        }
                        
                        if (bglAdres == evAdres) {
                            performans.lyKatSay++;
                            cout << "Kayit Dosyada Degil!" << endl;
                            performans.lyKatSay++;
                            break;
                        }
                    }
                }
            }
        }
        
        return ++performans.lyKatSay;
    }
    
private:
    void dosyayaYaz(const string& dosyaAdi) {
        ofstream dosya(dosyaAdi);
        performans.lyKatSay++;
        if (dosya.is_open()) {
            dosya << setw(5) << "Bagil Adres" << setw(14) << "Numara" << setw(20) << "Ad Soyad" << endl;
            performans.lyKatSay++;
            
            for (int i = 0; i < LINEER_YOKLAMA_BOYUT; i++) {
                performans.lyKatSay += 2;
                if (bayrak[i]) {
                    performans.lyKatSay += 2;
                    dosya << setw(7) << kayitlar[i].bagilAdr 
                          << setw(20) << kayitlar[i].numara 
                          << setw(20) << kayitlar[i].adSoyad << endl;
                } else {
                    performans.lyKatSay++;
                    dosya << setw(7) << i << setw(20) << " " << setw(20) << "" << endl;
                    performans.lyKatSay++;
                }
            }
            dosya.close();
        }
    }
};

// Lineer Yoklama - Kare Ortası
class LineerYoklamaKareOrt {
private:
    vector<bool> bayrak;
    vector<Kayit> kayitlar;
    
public:
    LineerYoklamaKareOrt() : bayrak(LINEER_YOKLAMA_BOYUT, false), kayitlar(LINEER_YOKLAMA_BOYUT) {}
    
    void kaydet(const vector<Kayit>& kayitlar) {
        for (const auto& kayit : kayitlar) {
            performans.lyKortSay++;
            int bglAdres = HashFonksiyonlari::kareOrtasi(kayit.numara, "lineerYoklama");
            performans.lyKortSay++;
            int evAdres = bglAdres;
            performans.lyKortSay++;
            
            while (this->bayrak[bglAdres]) {
                performans.lyKortSay++;
                bglAdres++;
                performans.lyKortSay++;
                
                if (bglAdres > LINEER_YOKLAMA_BOYUT - 1) {
                    performans.lyKortSay++;
                    bglAdres = 0;
                    performans.lyKortSay++;
                }
                
                if (bglAdres == evAdres) {
                    performans.lyKortSay++;
                    cout << "Dosya Doldu!" << endl;
                    performans.lyKortSay++;
                    break;
                }
            }
            
            if (!this->bayrak[bglAdres]) {
                performans.lyKortSay += 5;
                this->bayrak[bglAdres] = true;
                this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                this->kayitlar[bglAdres].numara = kayit.numara;
                this->kayitlar[bglAdres].bagilAdr = bglAdres;
            }
            
            performans.lyKortSay++;
        }
        
        dosyayaYaz("lineerYoklamaKareOrtasi.txt");
    }
    
    int ara(const vector<Kayit>& kayitlar) {
        int ogrSay = 0;
        
        for (const auto& kayit : kayitlar) {
            performans.lyKortSay += 2;
            int bglAdres = HashFonksiyonlari::kareOrtasi(kayit.numara, "lineerYoklama");
            performans.lyKortSay++;
            int evAdres = bglAdres;
            performans.lyKortSay++;
            
            bool bulundu = false;
            while (!bulundu) {
                performans.lyKortSay++;
                if (!bayrak[bglAdres]) {
                    performans.lyKortSay++;
                    cout << "Kayit Dosyada Degil!" << endl;
                    performans.lyKortSay++;
                    break;
                } else {
                    performans.lyKortSay++;
                    if (this->kayitlar[bglAdres].numara == kayit.numara) {
                        performans.lyKortSay++;
                        ogrSay++;
                        performans.lyKortSay++;
                        cout << ogrSay << ". " << this->kayitlar[bglAdres].numara 
                             << " " << this->kayitlar[bglAdres].adSoyad << endl;
                        performans.lyKortSay++;
                        bulundu = true;
                    } else {
                        performans.lyKortSay++;
                        bglAdres++;
                        performans.lyKortSay++;
                        
                        if (bglAdres > LINEER_YOKLAMA_BOYUT - 1) {
                            performans.lyKortSay++;
                            bglAdres = 0;
                            performans.lyKortSay++;
                        }
                        
                        if (bglAdres == evAdres) {
                            performans.lyKortSay++;
                            cout << "Kayit Dosyada Degil!" << endl;
                            performans.lyKortSay++;
                            break;
                        }
                    }
                }
            }
        }
        
        return ++performans.lyKortSay;
    }
    
private:
    void dosyayaYaz(const string& dosyaAdi) {
        ofstream dosya(dosyaAdi);
        performans.lyKortSay++;
        if (dosya.is_open()) {
            dosya << setw(5) << "Bagil Adres" << setw(14) << "Numara" << setw(20) << "Ad Soyad" << endl;
            performans.lyKortSay++;
            
            for (int i = 0; i < LINEER_YOKLAMA_BOYUT; i++) {
                performans.lyKortSay += 2;
                if (bayrak[i]) {
                    performans.lyKortSay += 2;
                    dosya << setw(7) << kayitlar[i].bagilAdr 
                          << setw(20) << kayitlar[i].numara 
                          << setw(20) << kayitlar[i].adSoyad << endl;
                } else {
                    performans.lyKortSay += 4;
                    dosya << setw(7) << i << setw(20) << " " << setw(20) << "" << endl;
                    performans.lyKortSay++;
                }
            }
            dosya.close();
        }
    }
};

// Ayrık Taşma - Bölen Kalan
class AyrikTasmaBolenKalan {
private:
    vector<bool> bayrak;
    vector<Kayit> kayitlar;
    int tasmaIndex;
    
public:
    AyrikTasmaBolenKalan() : bayrak(900, false), kayitlar(900), tasmaIndex(AYRIK_TASMA_BASLA) {}
    
    void kaydet(const vector<Kayit>& kayitlar) {
        for (const auto& kayit : kayitlar) {
            performans.atBkSay += 2;
            int bglAdres = HashFonksiyonlari::bolenKalan(kayit.numara, "ayrikTasma");
            performans.atBkSay++;
            
            if (!this->bayrak[bglAdres]) {
                performans.atBkSay++;
                this->bayrak[bglAdres] = true;
                performans.atBkSay++;
                this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                performans.atBkSay++;
                this->kayitlar[bglAdres].numara = kayit.numara;
                performans.atBkSay++;
                this->kayitlar[bglAdres].bagilAdr = bglAdres;
                performans.atBkSay++;
            } else {
                performans.atBkSay++;
                while (tasmaIndex < 900 && this->bayrak[tasmaIndex]) {
                    performans.atBkSay++;
                    tasmaIndex++;
                    performans.atBkSay++;
                }
                if (tasmaIndex < 900) {
                    bglAdres = tasmaIndex;
                    performans.atBkSay++;
                    this->bayrak[bglAdres] = true;
                    this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                    this->kayitlar[bglAdres].numara = kayit.numara;
                    this->kayitlar[bglAdres].bagilAdr = bglAdres;
                    tasmaIndex++;
                }
            }
        }
        
        dosyayaYaz("ayrikTasmaBolenKalan.txt");
    }
    
    int ara(const vector<Kayit>& kayitlar) {
        int ogrSay = 0;
        int tasma = AYRIK_TASMA_BASLA;
        
        for (const auto& kayit : kayitlar) {
            performans.atBkSay += 2;
            int aranan = kayit.numara;
            performans.atBkSay++;
            int bglAdr = HashFonksiyonlari::bolenKalan(aranan, "ayrikTasma");
            performans.atBkSay++;
            
            if (!this->bayrak[bglAdr]) {
                performans.atBkSay++;
                cout << "Ogrenci Bulunamadi" << endl;
                performans.atBkSay++;
            } else {
                performans.atBkSay++;
                bool bulundu = false;
                
                if (this->kayitlar[bglAdr].numara == aranan) {
                    performans.atBkSay++;
                    ogrSay++;
                    performans.atBkSay++;
                    cout << ogrSay << ". " << this->kayitlar[bglAdr].numara 
                         << " " << this->kayitlar[bglAdr].adSoyad << endl;
                    performans.atBkSay++;
                    bulundu = true;
                } else {
                    performans.atBkSay++;
                    bglAdr = tasma;
                    performans.atBkSay++;
                    tasma++;
                    performans.atBkSay++;
                    
                    while (!bulundu && bglAdr < 900) {
                        if (this->bayrak[bglAdr] && this->kayitlar[bglAdr].numara == aranan) {
                            ogrSay++;
                            cout << ogrSay << ". " << this->kayitlar[bglAdr].numara 
                                 << " " << this->kayitlar[bglAdr].adSoyad << endl;
                            bulundu = true;
                        } else if (!this->bayrak[bglAdr]) {
                            break;
                        } else {
                            bglAdr = tasma;
                            tasma++;
                        }
                        performans.atBkSay += 3;
                    }
                    
                    if (!bulundu) {
                        cout << "Ogrenci Bulunamadi" << endl;
                    }
                }
            }
        }
        
        return ++performans.atBkSay;
    }
    
private:
    void dosyayaYaz(const string& dosyaAdi) {
        ofstream dosya(dosyaAdi);
        performans.atBkSay++;
        if (dosya.is_open()) {
            dosya << setw(5) << "Bagil Adres" << setw(14) << "Numara" << setw(20) << "Ad Soyad" << endl;
            performans.atBkSay++;
            
            for (int i = 0; i < 900; i++) {
                performans.atBkSay += 2;
                if (i == AYRIK_TASMA_BASLA) {
                    performans.atBkSay++;
                    dosya << setw(35) << "AYRIK TASMA ALANI" << endl;
                    performans.atBkSay++;
                }
                if (bayrak[i]) {
                    performans.atBkSay++;
                    dosya << setw(7) << kayitlar[i].bagilAdr 
                          << setw(20) << kayitlar[i].numara 
                          << setw(20) << kayitlar[i].adSoyad << endl;
                    performans.atBkSay++;
                } else {
                    performans.atBkSay++;
                    dosya << setw(7) << i << setw(20) << " " << setw(20) << "" << endl;
                    performans.atBkSay++;
                }
            }
            dosya.close();
        }
    }
};

// Ayrık Taşma - Katlama
class AyrikTasmaKatlama {
private:
    vector<bool> bayrak;
    vector<Kayit> kayitlar;
    int tasmaIndex;
    
public:
    AyrikTasmaKatlama() : bayrak(900, false), kayitlar(900), tasmaIndex(AYRIK_TASMA_BASLA) {}
    
    void kaydet(const vector<Kayit>& kayitlar) {
        for (const auto& kayit : kayitlar) {
            performans.atKatSay += 2;
            int bglAdres = HashFonksiyonlari::katlama(kayit.numara, "ayrikTasma");
            performans.atKatSay++;
            
            if (!this->bayrak[bglAdres]) {
                performans.atKatSay++;
                this->bayrak[bglAdres] = true;
                performans.atKatSay++;
                this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                performans.atKatSay++;
                this->kayitlar[bglAdres].numara = kayit.numara;
                performans.atKatSay++;
                this->kayitlar[bglAdres].bagilAdr = bglAdres;
                performans.atKatSay++;
            } else {
                performans.atKatSay++;
                while (tasmaIndex < 900 && this->bayrak[tasmaIndex]) {
                    performans.atKatSay++;
                    tasmaIndex++;
                    performans.atKatSay++;
                }
                if (tasmaIndex < 900) {
                    bglAdres = tasmaIndex;
                    performans.atKatSay++;
                    this->bayrak[bglAdres] = true;
                    this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                    this->kayitlar[bglAdres].numara = kayit.numara;
                    this->kayitlar[bglAdres].bagilAdr = bglAdres;
                    tasmaIndex++;
                }
            }
        }
        
        dosyayaYaz("ayrikTasmaKatlama.txt");
    }
    
    int ara(const vector<Kayit>& kayitlar) {
        int ogrSay = 0;
        int tasma = AYRIK_TASMA_BASLA;
        
        for (const auto& kayit : kayitlar) {
            performans.atKatSay += 2;
            int aranan = kayit.numara;
            performans.atKatSay++;
            int bglAdr = HashFonksiyonlari::katlama(aranan, "ayrikTasma");
            performans.atKatSay++;
            
            if (!this->bayrak[bglAdr]) {
                performans.atKatSay += 2;
                cout << "Ogrenci Bulunamadi" << endl;
            } else {
                performans.atKatSay++;
                bool bulundu = false;
                
                if (this->kayitlar[bglAdr].numara == aranan) {
                    performans.atKatSay += 3;
                    ogrSay++;
                    cout << ogrSay << ". " << this->kayitlar[bglAdr].numara 
                         << " " << this->kayitlar[bglAdr].adSoyad << endl;
                } else {
                    performans.atKatSay += 3;
                    bglAdr = tasma;
                    tasma++;
                    
                    while (!bulundu && bglAdr < 900) {
                        if (this->bayrak[bglAdr] && this->kayitlar[bglAdr].numara == aranan) {
                            ogrSay++;
                            cout << ogrSay << ". " << this->kayitlar[bglAdr].numara 
                                 << " " << this->kayitlar[bglAdr].adSoyad << endl;
                            bulundu = true;
                        } else if (!this->bayrak[bglAdr]) {
                            break;
                        } else {
                            bglAdr = tasma;
                            tasma++;
                        }
                        performans.atKatSay += 3;
                    }
                    
                    if (!bulundu) {
                        cout << "Ogrenci Bulunamadi" << endl;
                    }
                }
            }
        }
        
        return ++performans.atKatSay;
    }
    
private:
    void dosyayaYaz(const string& dosyaAdi) {
        ofstream dosya(dosyaAdi);
        performans.atKatSay++;
        if (dosya.is_open()) {
            dosya << setw(5) << "Bagil Adres" << setw(14) << "Numara" << setw(20) << "Ad Soyad" << endl;
            performans.atKatSay++;
            
            for (int i = 0; i < 900; i++) {
                performans.atKatSay += 2;
                if (i == AYRIK_TASMA_BASLA) {
                    performans.atKatSay += 2;
                    dosya << setw(35) << "AYRIK TASMA ALANI" << endl;
                }
                if (bayrak[i]) {
                    performans.atKatSay++;
                    dosya << setw(7) << kayitlar[i].bagilAdr 
                          << setw(20) << kayitlar[i].numara 
                          << setw(20) << kayitlar[i].adSoyad << endl;
                    performans.atKatSay++;
                } else {
                    performans.atKatSay++;
                    dosya << setw(7) << i << setw(20) << " " << setw(20) << "" << endl;
                    performans.atKatSay++;
                }
            }
            dosya.close();
        }
    }
};

// Ayrık Taşma - Kare Ortası
class AyrikTasmaKareOrt {
private:
    vector<bool> bayrak;
    vector<Kayit> kayitlar;
    int tasmaIndex;
    
public:
    AyrikTasmaKareOrt() : bayrak(900, false), kayitlar(900), tasmaIndex(AYRIK_TASMA_BASLA) {}
    
    void kaydet(const vector<Kayit>& kayitlar) {
        for (const auto& kayit : kayitlar) {
            performans.atKortSay += 3;
            int bglAdres = HashFonksiyonlari::kareOrtasi(kayit.numara, "ayrikTasma");
            
            if (!this->bayrak[bglAdres]) {
                performans.atKortSay += 5;
                this->bayrak[bglAdres] = true;
                this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                this->kayitlar[bglAdres].numara = kayit.numara;
                this->kayitlar[bglAdres].bagilAdr = bglAdres;
            } else {
                performans.atKortSay++;
                while (tasmaIndex < 900 && this->bayrak[tasmaIndex]) {
                    performans.atKortSay += 2;
                    tasmaIndex++;
                }
                if (tasmaIndex < 900) {
                    bglAdres = tasmaIndex;
                    performans.atKortSay++;
                    this->bayrak[bglAdres] = true;
                    this->kayitlar[bglAdres].adSoyad = kayit.adSoyad;
                    this->kayitlar[bglAdres].numara = kayit.numara;
                    this->kayitlar[bglAdres].bagilAdr = bglAdres;
                    tasmaIndex++;
                }
            }
        }
        
        dosyayaYaz("ayrikTasmaKareOrtasi.txt");
    }
    
    int ara(const vector<Kayit>& kayitlar) {
        int ogrSay = 0;
        int tasma = AYRIK_TASMA_BASLA;
        
        for (const auto& kayit : kayitlar) {
            performans.atKortSay += 4;
            int aranan = kayit.numara;
            int bglAdr = HashFonksiyonlari::kareOrtasi(aranan, "ayrikTasma");
            
            if (!this->bayrak[bglAdr]) {
                performans.atKortSay += 2;
                cout << "Ogrenci Bulunamadi" << endl;
            } else {
                performans.atKortSay++;
                bool bulundu = false;
                
                if (this->kayitlar[bglAdr].numara == aranan) {
                    performans.atKortSay += 3;
                    ogrSay++;
                    cout << ogrSay << ". " << this->kayitlar[bglAdr].numara 
                         << " " << this->kayitlar[bglAdr].adSoyad << endl;
                } else {
                    performans.atKortSay += 3;
                    bglAdr = tasma;
                    tasma++;
                    
                    while (!bulundu && bglAdr < 900) {
                        if (this->bayrak[bglAdr] && this->kayitlar[bglAdr].numara == aranan) {
                            ogrSay++;
                            cout << ogrSay << ". " << this->kayitlar[bglAdr].numara 
                                 << " " << this->kayitlar[bglAdr].adSoyad << endl;
                            bulundu = true;
                        } else if (!this->bayrak[bglAdr]) {
                            break;
                        } else {
                            bglAdr = tasma;
                            tasma++;
                        }
                        performans.atKortSay += 3;
                    }
                    
                    if (!bulundu) {
                        cout << "Ogrenci Bulunamadi" << endl;
                    }
                }
            }
        }
        
        return ++performans.atKortSay;
    }
    
private:
    void dosyayaYaz(const string& dosyaAdi) {
        ofstream dosya(dosyaAdi);
        performans.atKortSay++;
        if (dosya.is_open()) {
            dosya << setw(5) << "Bagil Adres" << setw(14) << "Numara" << setw(20) << "Ad Soyad" << endl;
            performans.atKortSay++;
            
            for (int i = 0; i < 900; i++) {
                performans.atKortSay += 2;
                if (i == AYRIK_TASMA_BASLA) {
                    performans.atKortSay += 2;
                    dosya << setw(35) << "AYRIK TASMA ALANI" << endl;
                }
                if (bayrak[i]) {
                    performans.atKortSay += 2;
                    dosya << setw(7) << kayitlar[i].bagilAdr 
                          << setw(20) << kayitlar[i].numara 
                          << setw(20) << kayitlar[i].adSoyad << endl;
                } else {
                    performans.atKortSay += 5;
                    dosya << setw(7) << i << setw(20) << " " << setw(20) << "" << endl;
                    performans.atKortSay++;
                }
            }
            dosya.close();
        }
    }
};

// Lineer Arama (Hash kullanmadan)
int lineerAra(const vector<Kayit>& kayitlar) {
    int ogrSay = 0;
    
    for (const auto& kayit : kayitlar) {
        performans.lineerSay++;
        int aranan = kayit.numara;
        performans.lineerSay++;
        
        for (int j = MAX_KAYIT - 1; j >= 0; j--) {
            performans.lineerSay += 2;
            if (aranan == kayitlar[j].numara) {
                performans.lineerSay += 3;
                ogrSay++;
                cout << ogrSay << ". " << kayitlar[j].numara << " " << kayitlar[j].adSoyad << endl;
                break;
            }
        }
    }
    
    return ++performans.lineerSay;
}

// Sıralama fonksiyonu
void bubbleSort(vector<pair<string, int>>& dizi) {
    int n = dizi.size();
    for (int i = 0; i < n - 1; i++) {
        for (int j = i + 1; j < n; j++) {
            if (dizi[j].second < dizi[i].second) {
                swap(dizi[i], dizi[j]);
            }
        }
    }
}

// Konsol tabanli gorsellestirme
void konsolGorsellestirme() {
    vector<pair<string, int>> yontemler = {
        {"Lineer Yoklama Bolen Kalan", performans.lyBkSay},
        {"Lineer Yoklama Katlama", performans.lyKatSay},
        {"Lineer Yoklama Kare Ortasi", performans.lyKortSay},
        {"Ayrik Tasma Bolen Kalan", performans.atBkSay},
        {"Ayrik Tasma Kare Ortasi", performans.atKortSay},
        {"Ayrik Tasma Katlama", performans.atKatSay},
        {"Lineer Arama (Hash Yok)", performans.lineerSay}
    };
    
    bubbleSort(yontemler);
    
    cout << "\n" << string(70, '=') << endl;
    cout << "KULLANILAN YONTEMLERIN ADIM SAYISINA GORE ANALIZ TABLOSU" << endl;
    cout << string(70, '=') << endl;
    cout << setw(40) << "ARAMA TIPI" << setw(20) << "ADIM SAYISI" << endl;
    cout << string(70, '-') << endl;
    
    for (size_t i = 0; i < yontemler.size(); i++) {
        cout << setw(40) << yontemler[i].first 
             << setw(20) << yontemler[i].second;
        
        if (i == 0) {
            cout << "  <-- EN IYI PERFORMANS";
        } else if (i == yontemler.size() - 1) {
            cout << "  <-- EN KOTU PERFORMANS";
        }
        cout << endl;
    }
    
    cout << string(70, '=') << endl;
    
    // Bar grafik gosterimi
    if (yontemler.back().second > 0) {
        cout << "\nGorsel Performans Karsilastirmasi (Normalize Edilmis):\n";
        cout << string(70, '-') << endl;
        
        int maxAdim = yontemler.back().second;
        int barGenislik = 50;
        
        for (const auto& yontem : yontemler) {
            int barUzunluk = (yontem.second * barGenislik) / maxAdim;
            if (barUzunluk == 0 && yontem.second > 0) barUzunluk = 1;
            
            cout << setw(40) << left << yontem.first << " ";
            cout << string(barUzunluk, '#');
            cout << " (" << yontem.second << ")" << endl;
        }
    }
}

int main() {
    // Konsol ayarlarini yap
    konsolAyarla();
    
    vector<Kayit> kisiler(MAX_KAYIT);
    
    srand(static_cast<unsigned int>(time(nullptr)));
    
    cout << "Hash Tablosu Uygulamasi Baslatiliyor...\n" << endl;
    
    // Ana kayit dosyasi olustur
    cout << "Ana kayit dosyasi olusturuluyor..." << endl;
    anaKayitDosyasi(kisiler);
    cout << "Kayit.txt dosyasi olusturuldu.\n" << endl;
    
    // Lineer Yoklama - Bolen Kalan
    {
        LineerYoklamaBolenKalan lyBk;
        cout << "Lineer Yoklama - Bolen Kalan yontemi ile kayit yapiliyor..." << endl;
        lyBk.kaydet(kisiler);
        cout << "Arama yapiliyor..." << endl;
        int adimSayisi = lyBk.ara(kisiler);
        cout << setw(5) << adimSayisi 
             << " Adimda Lineer Yoklama Bolen Kalan Yontemiyle Bulunmustur.\n" << endl;
        Sleep(1000);
        system("cls");
    }
    
    // Lineer Yoklama - Katlama
    {
        LineerYoklamaKatlama lyKat;
        cout << "Lineer Yoklama - Katlama yontemi ile kayit yapiliyor..." << endl;
        lyKat.kaydet(kisiler);
        cout << "Arama yapiliyor..." << endl;
        int adimSayisi = lyKat.ara(kisiler);
        cout << setw(5) << adimSayisi 
             << " Adimda Lineer Yoklama Katlama Yontemiyle Bulunmustur.\n" << endl;
        Sleep(1000);
        system("cls");
    }
    
    // Lineer Yoklama - Kare Ortasi
    {
        LineerYoklamaKareOrt lyKort;
        cout << "Lineer Yoklama - Kare Ortasi yontemi ile kayit yapiliyor..." << endl;
        lyKort.kaydet(kisiler);
        cout << "Arama yapiliyor..." << endl;
        int adimSayisi = lyKort.ara(kisiler);
        cout << setw(5) << adimSayisi 
             << " Adimda Lineer Yoklama Kare Ortasi Yontemiyle Bulunmustur.\n" << endl;
        Sleep(1000);
        system("cls");
    }
    
    // Ayrik Tasma - Bolen Kalan
    {
        AyrikTasmaBolenKalan atBk;
        cout << "Ayrik Tasma - Bolen Kalan yontemi ile kayit yapiliyor..." << endl;
        atBk.kaydet(kisiler);
        cout << "Arama yapiliyor..." << endl;
        int adimSayisi = atBk.ara(kisiler);
        cout << adimSayisi 
             << " Adimda Ayrik Tasma Bolen Kalan Yontemiyle Bulunmustur.\n" << endl;
        Sleep(1000);
        system("cls");
    }
    
    // Ayrik Tasma - Katlama
    {
        AyrikTasmaKatlama atKat;
        cout << "Ayrik Tasma - Katlama yontemi ile kayit yapiliyor..." << endl;
        atKat.kaydet(kisiler);
        cout << "Arama yapiliyor..." << endl;
        int adimSayisi = atKat.ara(kisiler);
        cout << adimSayisi 
             << " Adimda Ayrik Tasma Katlama Yontemiyle Bulunmustur.\n" << endl;
        Sleep(1000);
        system("cls");
    }
    
    // Ayrik Tasma - Kare Ortasi
    {
        AyrikTasmaKareOrt atKort;
        cout << "Ayrik Tasma - Kare Ortasi yontemi ile kayit yapiliyor..." << endl;
        atKort.kaydet(kisiler);
        cout << "Arama yapiliyor..." << endl;
        int adimSayisi = atKort.ara(kisiler);
        cout << adimSayisi 
             << " Adimda Ayrik Tasma Kare Ortasi Yontemiyle Bulunmustur.\n" << endl;
        Sleep(1000);
        system("cls");
    }
    
    // Lineer Arama
    cout << "Lineer Arama (Hash yok) yapiliyor..." << endl;
    int adimSayisi = lineerAra(kisiler);
    cout << adimSayisi 
         << " Adimda Lineer Arama Yontemiyle Bulunmustur.\n" << endl;
    Sleep(1000);
    system("cls");
    
    // Sonuclari goster
    konsolGorsellestirme();
    
    cout << "\nProgram tamamlandi. Cikmak icin bir tusa basin...";
    cin.get();
    
    return 0;
}
