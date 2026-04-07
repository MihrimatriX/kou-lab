# PekFlix – JavaFX Netflix Klonu

Kullanıcı girişi, kayıt ve içerik listeleri olan basit bir Netflix benzeri masaüstü uygulaması (JavaFX).

## Gereksinimler

- JDK 11+
- MySQL sunucusu ve `pekflix` şeması (tablolar: `kullanici`, `program`, `kullaniciprogram` vb.)
- IDE’ye eklenmiş [MySQL Connector/J](https://dev.mysql.com/downloads/connector/j/) kütüphanesi (projede `pom.xml` yok; modül kütüphaneleri IDE üzerinden tanımlanır)

## Veritabanı bağlantısı (güvenli)

Hassas bilgi repoda tutulmaz. İsteğe bağlı ortam değişkenleri:

| Değişken | Açıklama | Varsayılan |
|----------|-----------|------------|
| `PEKFLIX_DB_URL` | JDBC URL | `jdbc:mysql://localhost:3308/pekflix` |
| `PEKFLIX_DB_USER` | MySQL kullanıcı | `root` |
| `PEKFLIX_DB_PASSWORD` | MySQL şifre | (boş) |

PowerShell örneği:

```powershell
$env:PEKFLIX_DB_URL = "jdbc:mysql://localhost:3306/pekflix"
$env:PEKFLIX_DB_USER = "root"
$env:PEKFLIX_DB_PASSWORD = "sifre"
```

## Çalıştırma

IDE’de `Main.java` sınıfını çalıştırın.

## Notlar

- Giriş ve kayıt sorguları parametreli (SQL injection riski azaltıldı).
- `UPDATE` ile izlenme süresi güncellemesi artık `executeUpdate` ile yapılıyor.
