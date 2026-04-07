# Kütüphane Otomasyon Sistemi (ASP.NET MVC)

Üye, kitap ve yönetim panelli kütüphane otomasyon sistemi.

## Gereksinimler

- .NET Framework 4.7.2 (MVC 5)
- Visual Studio veya MSBuild + .NET SDK (NuGet geri yükleme için)

## Veritabanı (SQLite)

Uygulama **SQLite** kullanır. Dosya yolu `Web.config` içindeki `KutuphaneDB` bağlantı dizgesindedir; varsayılan olarak `App_Data\Kutuphane.db` oluşturulur (`|DataDirectory|`).

İlk çalıştırmada veritabanı ve tablolar yoksa oluşturulur ve boşsa örnek kayıtlar eklenir:

| Rol   | Kullanıcı | Şifre |
|-------|-----------|-------|
| Admin | `admin`   | `123` |
| Üye   | `uye`     | `123` (girişte üye **ID** alanına `1` yazılmalıdır) |

Modeli değiştirirseniz mevcut `Kutuphane.db` dosyasını silip yeniden oluşturabilirsiniz.

## Çalıştırma

Visual Studio ile `SahaneKutuphane.sln` açın, NuGet geri yükleyin ve çalıştırın.

Komut satırından derleme:

`dotnet msbuild SahaneKutuphane.csproj /p:Configuration=Debug`

EF Core 3.1 + `Microsoft.EntityFrameworkCore.Sqlite` kullanılır (.NET Framework 4.7.2 ile uyumlu).
