#include "modern_kruskal.hpp"
#include "graphics_visualizer.hpp"
#include <iostream>
#include <string>

using namespace KruskalAlgorithm;

int main() {
    prepareConsole();
    try {
        std::cout << "=== KRUSKAL ALGORİTMASI - GÖRSEL UYGULAMA ===\n";
        std::cout << "Bu program Manhattan mesafesi kullanarak minimum spanning tree bulur.\n";
        std::cout << "Grafik penceresi açılacak ve sonuçlar görselleştirilecek.\n\n";
        
        KruskalMST mst;
        
        // Düğüm sayısını al
        int nodeCount = InputValidator::getValidInput(
            "Düğüm sayısını girin (2-20): ", 2, 20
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
        
        // Sonuçları göster
        mst.printResults();
        
        // Grafik görselleştirme
        std::cout << "\nGrafik penceresi açılıyor...\n";
        std::cout << "Kırmızı çizgiler: MST kenarları\n";
        std::cout << "Gri çizgiler: Diğer kenarlar\n";
        std::cout << "Mavi daireler: Düğümler\n";
        std::cout << "Pencereyi kapatmak için ESC tuşuna basın veya pencereyi kapatın.\n\n";
        
        GraphicsVisualizer visualizer;
        visualizer.visualize(mst);
        
        std::cout << "Görselleştirme tamamlandı.\n";
        
    } catch (const std::exception& e) {
        std::cerr << "Hata: " << e.what() << std::endl;
        return 1;
    }
    
    return 0;
}
