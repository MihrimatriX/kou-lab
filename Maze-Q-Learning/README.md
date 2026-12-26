# Q-Learning ile Labirent Çözücü

Q-Learning algoritması kullanarak labirentte hedefe ulaşan bir yapay zeka ajanı eğiten ve görselleştiren Python uygulaması.

## Özellikler

- 🎮 **Görsel Labirent Oluşturucu**: Dinamik olarak labirent oluşturma
- 🤖 **Q-Learning Algoritması**: Reinforcement Learning ile ajan eğitimi
- 🎨 **4 Farklı Tema**: Classic, Retro, Fiery, Argonzo
- 📊 **Gerçek Zamanlı Görselleştirme**: Ajanın hareketlerini ve Q-değerlerini görüntüleme
- 📈 **Performans Grafiği**: Eğitim sonunda bölüm başına hareket sayısını gösteren grafik

## Gereksinimler

- `RUN.bat` / hazır exe için gerekmez (`dist\Maze-Q-Learning\labirent.exe`)
- Kaynaktan çalıştırmak için Python 3.12 veya üzeri (exe 3.15 ile paketlenir)
- NumPy
- Pyglet
- Matplotlib

## Kurulum

1. Projeyi klonlayın veya indirin:
```bash
cd Maze-Q-Learning
```

2. Gerekli paketleri yükleyin:
```bash
pip install -r requirements.txt
```

## Kullanım

### Ana Uygulamayı Çalıştırma

```bash
python Maze_Training.py
```

### Uygulama Akışı

1. **Labirent Oluşturma**:
   - Genişlik ve yükseklik değerlerini girin (5-45 arası, örn: 13x13)
   - Tema seçin (Classic, Retro, Fiery, Argonzo)
   - "Labirent Oluştur" butonuna tıklayın

2. **Eğitim Parametrelerini Ayarlama**:
   - "YZ Eğit" butonuna tıklayın
   - Q-Learning parametrelerini ayarlayın:
     - **Alfa (α)**: Öğrenme oranı (varsayılan: 1.0)
     - **Gamma (γ)**: İndirim faktörü (varsayılan: 0.9)
     - **Epsilon (ε)**: Keşif oranı (varsayılan: 0.0)
     - **Duvar Ödülü**: Duvar çarpması için negatif ödül (varsayılan: -5)
     - **Hedef Ödülü**: Hedefe ulaşma için pozitif ödül (varsayılan: 5)

3. **Eğitimi Başlatma**:
   - "Eğitime Başla" butonuna tıklayın
   - Eğitim sırasında:
     - Ödülleri göster/gizle
     - Q değerlerini göster/gizle
     - Hızı ayarla (Hız Arttır/Hızı Azalt)
     - Eğitimi duraklat/devam ettir

4. **Eğitimi Sonlandırma**:
   - "Eğitimi Bitir" butonuna tıklayın
   - Eğitim sonunda performans grafiği gösterilecektir

## Dosya Yapısı

```
Maze-Q-Learning/
├── Maze_Training.py    # Ana görselleştirme ve eğitim uygulaması
├── QLearning.py        # Q-Learning algoritması implementasyonu
├── MazeGenerator.py    # Labirent oluşturma algoritması
├── tk_window.py        # Tkinter GUI arayüzü
├── requirements.txt    # Python bağımlılıkları
├── README.md          # Bu dosya
└── src/               # Görsel kaynaklar
    ├── agent.png
    ├── target.png
    ├── white.png
    ├── black.png
    ├── blue.png
    ├── orange.png
    ├── maroon.png
    └── light_gray.png
```

## Q-Learning Parametreleri Açıklaması

- **Alfa (α)**: Öğrenme oranı. Yeni bilginin Q-tablosuna ne kadar hızlı entegre edileceğini belirler. (0-1 arası)
- **Gamma (γ)**: Gelecek ödüllere verilen ağırlık. (0-1 arası)
- **Epsilon (ε)**: Keşif vs. sömürü dengesi. Yüksek epsilon daha fazla rastgele hareket demektir. (0-1 arası)
- **Duvar Ödülü**: Ajan duvara çarptığında alacağı negatif ödül
- **Hedef Ödülü**: Ajan hedefe ulaştığında alacağı pozitif ödül

## Notlar

- Labirent boyutları için tek sayı girmeniz önerilir (örneğin: 13, 15, 17)
- Eğitim sırasında ajan başlangıç noktasından hedefe ulaşmaya çalışır
- Her bölüm (episode) sonunda ajan başlangıç noktasına döner
- Eğitim ne kadar uzun sürerse, ajan o kadar iyi öğrenir

## Sorun Giderme

Eğer görseller yüklenmiyorsa:
- `src` klasörünün proje dizininde olduğundan emin olun
- Python scriptini proje kök dizininden çalıştırın

Eğer modül bulunamıyor hatası alıyorsanız:
- Tüm dosyaların aynı dizinde olduğundan emin olun
- Python path'inizin doğru olduğundan emin olun
