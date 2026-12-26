#!/bin/bash

echo "Gezgin Zeplin - Derleme ve Calistirma"
echo "====================================="

echo ""
echo "Java dosyalari derleniyor..."
javac -encoding UTF-8 -d out src/Zeplin.java src/Main.java

if [ $? -ne 0 ]; then
    echo "HATA: Derleme basarisiz!"
    exit 1
fi

echo ""
echo "Derleme basarili!"
echo ""
echo "Uygulama calistiriliyor..."
echo ""

java -cp out Main
