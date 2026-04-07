# E-Library

Windows Forms ve MySQL kullanan basit e-kütüphane / kullanıcı kayıt arayüzü örneği.

## Gereksinimler

- Visual Studio (Windows Forms, .NET Framework hedefi)
- MySQL sunucusu
- NuGet: `MySql.Data` (projede `packages` ile birlikte gelir)

## Veritabanı

Kodda iki farklı veritabanı adı geçer (`yaz_lab`, `prolab`). Yerel kurulumunuza göre MySQL’de veritabanını oluşturup aşağıdaki dosyalardaki bağlantı dizelerini düzenleyin:

- `Login_Window.cs` — `datasource`, `port`, `username`, `password`, `database`
- `Registeration_Window.cs` — `server`, `user id`, `database`
- `Baglanti.cs` — `server`, `database`, `uid`, `password`

Varsayılan olarak çoğu yerde kullanıcı `root` ve boş şifre kullanılır; kendi ortamınıza uyarlayın.

## Çalıştırma

Çözümü Visual Studio’da açıp başlangıç projesi olarak çalıştırın.

Taşınabilir **.NET SDK** ile (`dotnet build`, repo `RUN.bat`): Proje **x64** hedeflenir; `.resx` içindeki görseller için `GenerateResourceUsePreserializedResources` ve `System.Resources.Extensions` kullanılır (MSB4216 / MSB3823 önlemi).

```powershell
dotnet build E-Library.sln -c Release
.\bin\Release\ELibrary.exe
```
