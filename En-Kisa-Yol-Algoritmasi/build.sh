#!/bin/bash

echo "========================================"
echo "Kruskal Algorithm Build Script"
echo "========================================"

# Build klasörü oluştur
mkdir -p build
cd build

# CMake konfigürasyonu
echo "CMake konfigürasyonu yapılıyor..."
cmake .. -DCMAKE_BUILD_TYPE=Release
if [ $? -ne 0 ]; then
    echo "CMake konfigürasyonu başarısız!"
    exit 1
fi

# Projeyi derle
echo "Proje derleniyor..."
make -j$(nproc)
if [ $? -ne 0 ]; then
    echo "Derleme başarısız!"
    exit 1
fi

echo ""
echo "========================================"
echo "Derleme tamamlandı!"
echo "========================================"
echo ""
echo "Çalıştırılabilir dosyalar:"
echo "- ./kruskal_basic (Temel konsol uygulaması)"
echo "- ./kruskal_simple_visual (Basit görsel uygulama)"
echo "- ./kruskal_visual (Gelişmiş görsel uygulama - SFML gerekli)"
echo "- ./kruskal_test (Test uygulaması)"
echo ""

# Test çalıştır
echo "Test uygulaması çalıştırılıyor..."
./kruskal_test

echo ""
echo "Build script tamamlandı!"
