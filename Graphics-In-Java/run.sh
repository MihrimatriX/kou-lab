#!/bin/bash

echo "========================================"
echo "   Java Robot Simulasyon Projesi"
echo "========================================"
echo

echo "Proje derleniyor..."
javac -encoding UTF-8 -d build/classes -cp src src/prolab1/pkg3/*.java

if [ $? -ne 0 ]; then
    echo "HATA: Derleme başarısız oldu!"
    exit 1
fi

echo "Derleme başarılı!"
echo

echo "Proje çalıştırılıyor..."
echo "========================================"
java -Dfile.encoding=UTF-8 -cp build/classes prolab1.pkg3.ProLab13

if [ $? -ne 0 ]; then
    echo
    echo "HATA: Program çalıştırılamadı!"
    exit 1
fi

echo
echo "Program tamamlandı."

