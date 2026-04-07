#!/bin/bash

echo "========================================"
echo "  OCR Fis Okuma Uygulaması"
echo "========================================"
echo ""

# Maven'in yüklü olup olmadığını kontrol et
if ! command -v mvn &> /dev/null; then
    echo "HATA: Maven bulunamadı!"
    echo "Lütfen Maven'i yükleyin: https://maven.apache.org/download.cgi"
    exit 1
fi

echo "Maven bulundu. Proje derleniyor..."
echo ""

# Maven ile derle
mvn clean compile

if [ $? -ne 0 ]; then
    echo ""
    echo "HATA: Derleme başarısız!"
    exit 1
fi

echo ""
echo "Derleme başarılı. Uygulama başlatılıyor..."
echo ""

# Uygulamayı çalıştır
mvn exec:java -Dexec.mainClass="Tesseract.AnaEkran"

