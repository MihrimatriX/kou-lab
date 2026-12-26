# Yuv-Rgb derleme

Qt kullanılmaz; yalnızca C++17 ve MSVC (veya CMake + uyumlu derleyici).

## Windows — önerilen

1. Visual Studio’da **Desktop development with C++** iş yükünü kurun.
2. `Yuv-Rgb` klasöründe `compile-cli-msvc.bat` çalıştırın.  
3. Çıktı: `build-msvc\yuv_rgb_cli.exe`

Çift tıklamayla kullanım için `RUN.bat` yeterlidir (exe yoksa önce llvm-mingw ile derler).

## CMake

```powershell
cd Yuv-Rgb
cmake -B build-cli -S .
cmake --build build-cli --config Release
```

Çıktı genelde `build-cli\Release\yuv_rgb_cli.exe` (oluşturucuya göre değişir).
