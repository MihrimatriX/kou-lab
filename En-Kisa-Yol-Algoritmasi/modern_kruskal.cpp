#include "modern_kruskal.hpp"
#include <iostream>
#include <string>

using namespace KruskalAlgorithm;

int main() {
    prepareConsole();
    try {
        std::cout << "=== KRUSKAL ALGORİTMASI - EN KISA YOL BULMA ===\n";
        std::cout << "Bu program Manhattan mesafesi kullanarak minimum spanning tree bulur.\n\n";
        
        KruskalMST mst;
        
        // Düğüm sayısını al
        int nodeCount = InputValidator::getValidInput(
            "Düğüm sayısını girin (2-100): ", 2, 100
        );
        
        std::cout << "\nLütfen " << nodeCount << " düğümün koordinatlarını girin (0-20 arası):\n";
        std::cout << std::string(50, '=') << "\n";
        
        // Düğümleri al
        for (int i = 0; i < nodeCount; ++i) {
            std::cout << "\nD" << i << " düğümü:\n";
            
            int x = InputValidator::getValidInput(
                "  X koordinatı (0-20): ", 0, 20
            );
            
            int y = InputValidator::getValidInput(
                "  Y koordinatı (0-20): ", 0, 20
            );
            
            try {
                mst.addNode(Point(x, y));
                std::cout << "  ✓ D" << i << " düğümü eklendi: (" << x << "," << y << ")\n";
            } catch (const std::exception& e) {
                std::cout << "  ✗ Hata: " << e.what() << "\n";
                --i; // Tekrar dene
            }
        }
        
        // Düğümleri göster
        mst.printNodes();
        
        // Kruskal algoritmasını çalıştır
        std::cout << "\nKruskal algoritması çalıştırılıyor...\n";
        mst.findMST();
        
        // Tüm kenarları göster (findMST içinde oluşturulup sıralanıyorlar)
        mst.printAllEdges();
        
        // Sonuçları göster
        mst.printResults();
        
        std::cout << "\nProgram tamamlandı. Çıkmak için Enter'a basın...\n";
        std::cin.get();
        
    } catch (const std::exception& e) {
        std::cerr << "Hata: " << e.what() << std::endl;
        return 1;
    }
    
    return 0;
}
