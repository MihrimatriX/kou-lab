# OpenCV Görüntü İşleme (C++/CLI WinForms)

Histogram ve kanal işleme formlarıyla basit görüntü işleme örnekleri.

## Gereksinimler

- **Visual Studio 2022** (veya Build Tools) — C++/CLI ve MSVC (`v143` veya projede **Platform Toolset** ile uyumlu sürüm).
- **OpenCV** Windows ön derlemesi (`build\x64\vc16\lib`, `build\include`). Örnek: `opencv_world4100.lib` (4.10.0).

## OpenCV yolu

1. [OpenCV releases](https://github.com/opencv/opencv/releases) üzerinden Windows paketini indirip açın, **veya** repo kökünden:
   ```powershell
   .\scripts\bootstrap-opencv.ps1
   $env:OPENCV_DIR = "$PWD\.tools\opencv\build"
   ```
2. İsterseniz `opencv.props` içinde `OpenCvRoot` ve gerekirse `OpenCvWorldLib` (ör. `opencv_world490.lib`) değerlerini düzenleyin.
3. Paketinizde kütüphane klasörü `vc15` ise, `yazLabProject1.vcxproj` içindeki `AdditionalLibraryDirectories` satırlarında `vc16` → `vc15` yapın.

## Derleme

- Visual Studio: `yazLabProject1.sln` açıp **Release | x64** derleyin.
- Komut satırı:
  ```powershell
  $env:OPENCV_DIR = "C:\path\to\opencv\build"
  .\scripts\build-opencv-msbuild.ps1
  ```

Çalıştırırken `opencv_world*.dll` dosyasını `PATH`'e ekleyin veya çıktı `.exe` ile aynı klasöre kopyalayın (`%OPENCV_DIR%\x64\vc16\bin`).

## Derleme notları (MSB3644 / MSCOREE)

- **MSB3644** (.NET referans derlemeleri): `packages.config` + `Microsoft.NETFramework.ReferenceAssemblies.net472` kullanılır; `build-opencv-msbuild.ps1` gerekirse `nuget restore` çalıştırır.
- **MSCOREE.lib**: Minimal kurulumlarda eksik olabilir; `stub\mscoree.def` ile üretilen `stub\x64\mscoree.lib` (veya Win32 için `stub\x86`) bağlanır. Yeniden oluşturmak için `stub\x64` içinde: `lib.exe /def:..\mscoree.def /out:mscoree.lib /machine:x64`.
- **Çalışma zamanı**: Derleme sonrası `opencv_world4100.dll` hedef klasöre kopyalanır (`CopyOpenCvRuntimeDll`). Kalıcı PATH için repo kökünde: `.\scripts\add-opencv-bin-to-user-path.ps1`
- **Smoke test** (native + bu proje): `.\scripts\verify-runnable-outputs.ps1`
