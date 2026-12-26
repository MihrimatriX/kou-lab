# OpenCV Görüntü İşleme (C++/CLI WinForms)

Histogram ve kanal işleme formlarıyla basit görüntü işleme örnekleri.

## Gereksinimler

- **Visual Studio 2026** — C++ masaüstü iş yükü, MSVC `v145`, .NET Framework 4.8 hedef paketi.
- **OpenCV 5.1.0** Windows ön derlemesi (`build\x64\vc16\lib`, `build\include`); betik kendisi indirir.

## OpenCV yolu

1. [OpenCV releases](https://github.com/opencv/opencv/releases) üzerinden Windows paketini indirip açın, **veya** repo kökünden:
   ```powershell
   .\scripts\bootstrap-native.ps1 -Only opencv
   ```
2. İsterseniz `opencv.props` içinde `OpenCvRoot` ve gerekirse `OpenCvWorldLib` (ör. `opencv_world4100.lib`) değerlerini düzenleyin.
3. Paketinizde kütüphane klasörü `vc15` ise, `yazLabProject1.vcxproj` içindeki `AdditionalLibraryDirectories` satırlarında `vc16` → `vc15` yapın.

## Derleme

- Visual Studio: `yazLabProject1.sln` açıp **Release | x64** derleyin.
- Komut satırı:
  ```powershell
  .\scripts\build-native.ps1 -Project OpenCV-Image-Processing
  ```

Çıktı: `dist\OpenCV-Image-Processing\yazLabProject1.exe`; OpenCV ve VC++ DLL'leri yanındadır, ayrıca kurulum gerekmez.

## Derleme notları (MSB3644 / MSCOREE)

- **MSB3644** (.NET referans derlemeleri): .NET Framework 4.8 hedef paketi yoksa `packages.config` içindeki `Microsoft.NETFramework.ReferenceAssemblies.net48` kullanılır; `build-native.ps1` gerekirse geri yükler.
- **MSCOREE.lib**: .NET Framework SDK ile gelir. Eksikse `stub\mscoree.def` ile üretilebilir; `stub\x64` içinde: `lib.exe /def:..\mscoree.def /out:mscoree.lib /machine:x64`.
- **Çalışma zamanı**: Derleme sonrası `opencv_world510.dll` hedef klasöre kopyalanır (`CopyOpenCvRuntimeDll`).
