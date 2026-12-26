// windows.h, "using namespace std" iceren basliklardan once gelmeli (std::byte cakismasi)
#ifdef _WIN32
#include <windows.h>
#include <conio.h>
#endif
#include <iostream>
#include <fstream>
#include <vector>
#include <sstream>
#include <chrono>
#include <string>
#include <stdexcept>
#include <exception>
#include "header/huffman.h"
#include "header/fixedhuffman.h"
#include "header/deflate.h"
#include "header/lz77.h"

using namespace std;

string readFile(string path);

int calistir(int argc, char* argv[])
{
    string inputPath = "input.txt";
    string outputPath = "output.txt";
    
    // Komut satırı argümanları varsa kullan
    if (argc > 1) {
        inputPath = argv[1];
    }
    if (argc > 2) {
        outputPath = argv[2];
    }
    
    cout << "Giriş dosyası: " << inputPath << endl;
    cout << "Çıkış dosyası: " << outputPath << endl;
    
    try {
        string metin = readFile(inputPath);
        if (metin.empty()) {
            cout << "Hata: Dosya okunamadı veya boş!" << endl;
            return 1;
        }
        cout << "Dosya okundu. Boyut: " << metin.length() << " karakter" << endl;
        deflate(metin, 256, 256, outputPath);
        cout << "Sıkıştırma tamamlandı!" << endl;
    } catch (const exception& e) {
        cout << "Hata: " << e.what() << endl;
        return 1;
    }
    
    return 0;
}

int main(int argc, char* argv[])
{
#ifdef _WIN32
    SetConsoleOutputCP(CP_UTF8);
#endif
    int sonuc = calistir(argc, argv);
#ifdef _WIN32
    // Çift tıklamayla açıldıysa mesajlar okunmadan pencere kapanmasın
    DWORD pid;
    if (GetConsoleProcessList(&pid, 1) == 1) {
        cout << "\nKapatmak için bir tuşa basın..." << flush;
        _getch();
    }
#endif
    return sonuc;
}

string readFile(string path)
{
    ifstream ifs(path);
    if (!ifs.is_open()) {
        cerr << "Dosya açılamadı: " << path << endl;
        return "";
    }
    
    string fileStr;
    string line;
    
    while (getline(ifs, line)) {
        fileStr += line + "\n";
    }
    
    // Son newline'ı kaldır (eğer varsa)
    if (!fileStr.empty() && fileStr.back() == '\n') {
        fileStr.pop_back();
    }
    
    ifs.close();
    return fileStr;
}
