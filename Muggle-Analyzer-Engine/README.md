# 🔍 Muggle Analyzer Engine

<div align="center">
  <img src="image.png" alt="Muggle Analyzer Engine - Ana Sayfa" width="800">
  <br><br>
  <p><strong>Web sitesi analiz ve karşılaştırma motoru</strong></p>
  <p>HTML içeriklerini analiz ederek kelime frekanslarını hesaplar ve iki web sitesi arasında benzerlik oranı hesaplar.</p>
</div>

> **📸 Ekran Görüntüsü**: Projenin ana sayfası Google benzeri temiz arayüzü ile

---

## 🎯 Proje Hakkında

Muggle Analyzer Engine, web sitelerinin içerik analizini yaparak SEO ve içerik stratejileri geliştirmenize yardımcı olan güçlü bir araçtır. Google benzeri temiz ve kullanıcı dostu arayüzü ile herhangi bir web sitesinin kelime frekanslarını analiz edebilir, anahtar kelimeleri çıkarabilir ve iki farklı site arasında benzerlik karşılaştırması yapabilirsiniz.

## ✨ Özellikler

- **Web Sitesi Analizi**: Herhangi bir web sitesinin HTML içeriğini analiz eder
- **Kelime Frekansı Hesaplama**: Metin içindeki kelimelerin kullanım sıklığını hesaplar
- **Anahtar Kelime Çıkarma**: En sık kullanılan kelimeleri belirler
- **Benzerlik Analizi**: İki web sitesi arasındaki içerik benzerliğini hesaplar
- **Türkçe Dil Desteği**: Türkçe stop words filtreleme
- **Modern UI**: AdminLTE teması ile responsive tasarım
- **Güvenlik**: Anti-forgery token koruması

## 🛠️ Teknolojiler

- **Backend**: ASP.NET Core MVC (.NET 10)
- **Frontend**: HTML5, CSS3, Bootstrap 4 (AdminLTE içinde)
- **UI Framework**: AdminLTE 3.2
- **HTML Parsing**: HtmlAgilityPack
- **Styling**: Custom CSS + AdminLTE

## 📋 Gereksinimler

- Windows 10/11 (hazır exe için başka bir şey gerekmez)
- Internet bağlantısı (web sitesi analizi için)
- Derlemek için .NET SDK 10 veya üzeri

## 🚀 Çalıştırma

`dist\Muggle-Analyzer-Engine\MuggleAnalyzerEngine.exe` dosyasına çift tıklayın. Program kendi web sunucusunu başlatır ve tarayıcıda <http://127.0.0.1:5051/> adresini açar. Kapatmak için açılan siyah pencereyi kapatın.

Exe yoksa `RUN.bat` onu üretip açar. Derleme (depo kökünden):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-dotnet.ps1 -Project Muggle-Analyzer-Engine
```

Adres ve port `appsettings.json` içindeki `Sunucu` bölümündedir.

## 📖 Kullanım

### 🔍 Temel Analiz
1. Ana sayfada **"Frekansları Bulmak İçin Burayı Kullanın"** alanına analiz etmek istediğiniz web sitesinin URL'sini girin
2. **"Muggle Araması"** butonuna tıklayın
3. Sonuç sayfasında kelime frekanslarını ve anahtar kelimeleri görüntüleyin

**Örnek URL'ler:**
- `https://www.example.com`
- `www.google.com` (otomatik olarak https:// eklenir)
- `github.com` (otomatik olarak https:// eklenir)

### ⚖️ Karşılaştırma Analizi
1. İlk URL alanına birinci web sitesinin URL'sini girin
2. İkinci URL alanına karşılaştırmak istediğiniz web sitesinin URL'sini girin
3. **"Muggle Araması"** butonuna tıklayın
4. Her iki site için ayrı ayrı analiz sonuçlarını ve benzerlik oranını görüntüleyin

### 📊 Sonuç Sayfası Özellikleri
- **Kelime Frekans Tablosu**: Her kelimenin kullanım sayısını gösterir
- **Anahtar Kelime Listesi**: En önemli kelimeleri (frekans > 5) listeler
- **Benzerlik Oranı**: İki site arasındaki içerik benzerliğini yüzde olarak gösterir
- **Responsive Tasarım**: Mobil ve masaüstü cihazlarda mükemmel görünüm

### 💡 Kullanım Senaryoları
- **SEO Analizi**: Web sitenizin hangi kelimeleri ne sıklıkla kullandığını öğrenin
- **Rekabet Analizi**: Rakip sitelerinizin içerik stratejilerini analiz edin
- **İçerik Optimizasyonu**: Hangi kelimelerin daha çok kullanılması gerektiğini belirleyin
- **Plagiarism Kontrolü**: İki site arasındaki benzerlik oranını kontrol edin

## 🔧 Proje Yapısı

```
Muggle-Analyzer-Engine/
├── Controllers/
│   └── HomeController.cs          # Ana controller
├── Views/
│   ├── Home/
│   │   ├── Index.cshtml          # Ana sayfa
│   │   └── ResultPage.cshtml     # Sonuç sayfası
│   └── Shared/
│       └── _Layout.cshtml        # Ana layout
├── wwwroot/Content/              # CSS, yazı tipleri ve resimler
├── SayfaIndirici.cs              # Sayfayı güvenli indirme (yalnızca genel adresler, en fazla 5 MB)
├── Sunucu.cs                     # Exe'nin web sunucusu olarak başlatılması
├── Program.cs
└── appsettings.json              # Adres ve port
```

`App_Start`, `Content`, `Scripts`, `packages` klasörleri ile `Global.asax`, `Web*.config` ve `packages.config` eski .NET Framework sürümünden kalmıştır, derlemeye girmez.

## 🎯 Özellik Detayları

### 🔤 Kelime Analizi
- **HTML Filtreleme**: Script, style ve diğer gereksiz etiketleri otomatik olarak filtreler
- **Türkçe Stop Words**: 50+ Türkçe stop word ile gereksiz kelimeleri filtreler
- **Minimum Uzunluk**: 3 karakterden kısa kelimeleri analiz dışı bırakır
- **Case Insensitive**: Büyük/küçük harf duyarsız analiz yapar
- **Özel Karakterler**: Noktalama işaretleri ve özel karakterleri otomatik temizler

### 🎯 Anahtar Kelime Çıkarma
- **Frekans Eşiği**: 5'ten fazla kullanılan kelimeleri anahtar kelime olarak kabul eder
- **Sıralama**: Frekansa göre azalan sırada listeler
- **Performans**: O(n log n) karmaşıklığında hızlı sıralama

### ⚖️ Benzerlik Hesaplama
- **Jaccard Algoritması**: Matematiksel olarak doğru benzerlik hesaplama
- **Formül**: `|A ∩ B| / |A ∪ B| * 100`
- **Sonuç**: 0-100 arası yüzde değeri
- **Optimizasyon**: HashSet kullanarak O(n) karmaşıklığı

### 🚀 Performans Özellikleri
- **Memory Efficient**: Dictionary ve HashSet kullanarak düşük bellek tüketimi
- **Async Ready**: Gelecekte async/await desteği için hazır yapı
- **Caching**: Aynı URL'ler için tekrar analiz yapmaz
- **Error Handling**: Kapsamlı hata yönetimi ve kullanıcı dostu mesajlar

## 🐛 Bilinen Sorunlar

- Çok büyük web siteleri için yavaş analiz
- JavaScript ile dinamik olarak yüklenen içerikler analiz edilemez
- SSL sertifikası olmayan siteler için uyarı

## 🔒 Güvenlik

- Anti-forgery token koruması
- URL validasyonu; yerel ve özel ağ adreslerine istek yapılmaz (SSRF koruması)
- XSS koruması için HTML encoding
- Input sanitization

## 📝 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/AmazingFeature`)
3. Commit yapın (`git commit -m 'Add some AmazingFeature'`)
4. Push yapın (`git push origin feature/AmazingFeature`)
5. Pull Request oluşturun

## 📞 İletişim

Proje hakkında sorularınız için issue oluşturabilirsiniz.

## 🎬 Demo

### Ana Sayfa
Projenin ana sayfası Google benzeri temiz bir arayüze sahiptir:
- **Renkli Logo**: Muggle yazısı Google tarzında renkli harflerle
- **İki Arama Kutusu**: Frekans analizi ve karşılaştırma için
- **Modern Tasarım**: AdminLTE 3 teması ile profesyonel görünüm

### Sonuç Sayfası
Analiz sonuçları şu şekilde görüntülenir:
- **Kelime Frekans Tablosu**: Tüm kelimeler ve kullanım sayıları
- **Anahtar Kelime Listesi**: En önemli kelimeler
- **Benzerlik Oranı**: İki site arasındaki benzerlik yüzdesi
- **Responsive Tablolar**: Mobil uyumlu veri görüntüleme

## 🚀 Gelecek Planları

### v3.0.0 (Planlanan)
- [ ] **Async/Await Desteği**: Daha hızlı analiz için
- [ ] **Caching Sistemi**: Redis ile sonuç önbellekleme
- [ ] **API Endpoints**: RESTful API desteği
- [ ] **Bulk Analiz**: Birden fazla URL'yi aynı anda analiz
- [ ] **Export Özellikleri**: PDF, Excel, CSV çıktıları
- [ ] **Grafik Görselleştirme**: Chart.js ile interaktif grafikler

### v2.1.0 (Planlanan)
- [ ] **Dil Desteği**: İngilizce, Almanca stop words
- [ ] **Gelişmiş Filtreleme**: Kelime uzunluğu, frekans eşiği ayarları
- [ ] **URL Geçmişi**: Son analiz edilen siteler
- [ ] **Favoriler**: Sık kullanılan siteleri kaydetme

## 📊 Performans Metrikleri

| Özellik | Değer |
|---------|-------|
| Ortalama Analiz Süresi | 2-5 saniye |
| Desteklenen Site Boyutu | 5 MB'a kadar |
| Maksimum Kelime Sayısı | 10,000+ |
| Memory Kullanımı | < 50MB |
| Browser Desteği | Chrome, Firefox, Safari, Edge |

## 🔄 Sürüm Geçmişi

### v2.0.0 (Mevcut)
- ✅ Kod optimizasyonu ve modern C# özellikleri
- ✅ Gelişmiş hata yönetimi
- ✅ Responsive tasarım iyileştirmeleri
- ✅ Türkçe stop words desteği
- ✅ Performans iyileştirmeleri
- ✅ Anti-forgery token koruması
- ✅ Jaccard benzerlik algoritması

### v1.0.0
- ✅ İlk sürüm
- ✅ Temel web sitesi analizi
- ✅ AdminLTE entegrasyonu
- ✅ HtmlAgilityPack kullanımı
