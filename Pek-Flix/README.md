# PekFlix – JavaFX Netflix Klonu

Kullanıcı girişi, kayıt ve içerik listeleri olan basit bir Netflix benzeri masaüstü uygulaması (JavaFX).

## Gereksinimler

- MySQL sunucusu
- Exe için başka kurulum gerekmez (Java ve JavaFX pakete gömülüdür)
- Kaynaktan derlemek için JDK 25 ve Maven

## Veritabanı

```bash
mysql -u root -p < database/schema.sql
```

Tabloları, örnek programları, `demo@pekflix.local` / `demo123` kullanıcısını ve uygulamanın `kou` / `kou_lab` MySQL hesabını oluşturur.

Bağlantı ayarları programın yanındaki `db.properties` dosyasındadır. Ortam değişkenleri varsa önceliklidir:

| Değişken | Açıklama | Varsayılan |
|----------|-----------|------------|
| `PEKFLIX_DB_URL` | JDBC URL | `jdbc:mysql://127.0.0.1:3306/pekflix` |
| `PEKFLIX_DB_USER` | MySQL kullanıcı | `kou` |
| `PEKFLIX_DB_PASSWORD` | MySQL şifre | `kou_lab` |

## Çalıştırma

```powershell
# Exe (depo kökünde); çıktı: dist\Pek-Flix\PekFlix.exe
.\scripts\build-java.ps1 -Project Pek-Flix

# Kaynaktan
mvn compile javafx:run
```

## Notlar

- Giriş ve kayıt sorguları parametreli (SQL injection riski azaltıldı).
- **İZLE**, tabloda seçili programın izlenme süresini giriş yapan kullanıcı için kaydeder; "Nerde Kaldım?" ve "Izledim ?" sütunları bu kaydı gösterir.
- Şifreler PBKDF2 özeti olarak saklanır; eski düz metin kayıtlar ilk girişte özetle değiştirilir.
- JFoenix artık geliştirilmediği için standart JavaFX kontrolleri kullanılır (`src/pekflix.css`).
