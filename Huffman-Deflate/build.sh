#!/bin/bash

echo "Huffman-Deflate Derleme Scripti"
echo ""

# C++ derleyici kontrolü
if ! command -v g++ &> /dev/null; then
    echo "Hata: g++ bulunamadı!"
    echo "Lütfen g++ yükleyin: sudo apt-get install g++ (Ubuntu/Debian)"
    exit 1
fi

echo "Derleme başlatılıyor..."

# Derleme
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/main.cpp -o src/main.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/deflate.cpp -o src/deflate.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/huffman.cpp -o src/huffman.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/fixedhuffman.cpp -o src/fixedhuffman.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/lz77.cpp -o src/lz77.o

# Linking
echo "Linking..."
g++ -std=c++11 -Wall -Wextra -O2 -s -Isrc -o huffman-deflate src/main.o src/deflate.o src/huffman.o src/fixedhuffman.o src/lz77.o

if [ $? -eq 0 ]; then
    echo ""
    echo "Derleme başarılı!"
    echo "Çalıştırmak için: ./huffman-deflate input.txt output.txt"
    chmod +x huffman-deflate
else
    echo ""
    echo "Derleme başarısız!"
    exit 1
fi
