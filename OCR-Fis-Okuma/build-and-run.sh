#!/bin/bash

echo "========================================"
echo "  OCR Fis Okuma - Build and Run"
echo "========================================"
echo ""

# Maven'in yüklü olup olmadığını kontrol et
if ! command -v mvn &> /dev/null; then
    echo "HATA: Maven bulunamadı!"
    echo "Lütfen Maven'i yükleyin: https://maven.apache.org/download.cgi"
    exit 1
fi

echo "[1/3] Maven bağımlılıkları indiriliyor..."
mvn dependency:resolve

echo ""
echo "[2/3] Proje derleniyor ve paketleniyor..."
mvn clean package

if [ $? -ne 0 ]; then
    echo ""
    echo "HATA: Derleme başarısız!"
    exit 1
fi

echo ""
echo "[3/3] JAR dosyası oluşturuldu: target/fis-okuma-1.0.0.jar"
echo ""
echo "Uygulama başlatılıyor..."
echo ""

# JAR dosyasını çalıştır
java -jar target/fis-okuma-1.0.0.jar

if [ $? -ne 0 ]; then
    echo ""
    echo "HATA: Uygulama çalıştırılamadı!"
    echo "Alternatif: mvn exec:java -Dexec.mainClass=\"Tesseract.AnaEkran\""
    exit 1
fi

