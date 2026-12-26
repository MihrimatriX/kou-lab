#include "modern_kruskal.hpp"
#include <cassert>
#include <iostream>
#include <chrono>

using namespace KruskalAlgorithm;

void testBasicFunctionality() {
    std::cout << "Temel işlevsellik testleri...\n";
    
    KruskalMST mst;
    
    // Test 1: Basit üçgen
    mst.addNode(Point(0, 0));
    mst.addNode(Point(1, 0));
    mst.addNode(Point(0, 1));
    
    mst.findMST();
    
    assert(mst.getNodeCount() == 3);
    assert(mst.getMSTEdges().size() == 2);
    assert(mst.getTotalWeight() == 2); // 1 + 1 = 2
    
    std::cout << "✓ Üçgen testi başarılı\n";
    
    // Test 2: Kare
    KruskalMST mst2;
    mst2.addNode(Point(0, 0));
    mst2.addNode(Point(2, 0));
    mst2.addNode(Point(2, 2));
    mst2.addNode(Point(0, 2));
    
    mst2.findMST();
    
    assert(mst2.getNodeCount() == 4);
    assert(mst2.getMSTEdges().size() == 3);
    assert(mst2.getTotalWeight() == 6); // 2 + 2 + 2 = 6
    
    std::cout << "✓ Kare testi başarılı\n";
}

void testEdgeCases() {
    std::cout << "Sınır durumları testleri...\n";
    
    // Test 1: Minimum düğüm sayısı
    KruskalMST mst;
    mst.addNode(Point(0, 0));
    mst.addNode(Point(1, 1));
    
    mst.findMST();
    assert(mst.getMSTEdges().size() == 1);
    assert(mst.getTotalWeight() == 2);
    
    std::cout << "✓ Minimum düğüm testi başarılı\n";
    
    // Test 2: Aynı koordinat hatası
    KruskalMST mst2;
    mst2.addNode(Point(0, 0));
    
    try {
        mst2.addNode(Point(0, 0));
        assert(false); // Bu satıra ulaşmamalı
    } catch (const std::exception&) {
        // Beklenen hata
    }
    
    std::cout << "✓ Aynı koordinat hatası testi başarılı\n";
}

void testUnionFind() {
    std::cout << "Union-Find testleri...\n";
    
    UnionFind uf(5);
    
    // Başlangıçta her düğüm kendi kümesinde
    for (int i = 0; i < 5; ++i) {
        assert(uf.find(i) == i);
    }
    
    // Union işlemleri
    assert(uf.unite(0, 1) == true);
    assert(uf.connected(0, 1) == true);
    assert(uf.find(0) == uf.find(1));
    
    assert(uf.unite(2, 3) == true);
    assert(uf.connected(2, 3) == true);
    
    assert(uf.unite(1, 2) == true);
    assert(uf.connected(0, 3) == true);
    
    // Zaten bağlı düğümleri birleştirmeye çalış
    assert(uf.unite(0, 3) == false);
    
    std::cout << "✓ Union-Find testleri başarılı\n";
}

void testManhattanDistance() {
    std::cout << "Manhattan mesafesi testleri...\n";
    
    Point p1(0, 0);
    Point p2(3, 4);
    Point p3(1, 1);
    
    assert(p1.manhattanDistance(p2) == 7);
    assert(p2.manhattanDistance(p1) == 7);
    assert(p1.manhattanDistance(p3) == 2);
    assert(p1.manhattanDistance(p1) == 0);
    
    std::cout << "✓ Manhattan mesafesi testleri başarılı\n";
}

void runPerformanceTest() {
    std::cout << "Performans testi...\n";
    
    KruskalMST mst;
    
    // 50 düğüm ekle
    for (int i = 0; i < 50; ++i) {
        mst.addNode(Point(i % 10, i / 10));
    }
    
    auto start = std::chrono::high_resolution_clock::now();
    mst.findMST();
    auto end = std::chrono::high_resolution_clock::now();
    
    auto duration = std::chrono::duration_cast<std::chrono::milliseconds>(end - start);
    
    std::cout << "50 düğüm için MST hesaplama süresi: " << duration.count() << " ms\n";
    std::cout << "MST ağırlığı: " << mst.getTotalWeight() << " birim\n";
    std::cout << "MST kenar sayısı: " << mst.getMSTEdges().size() << "\n";
    
    std::cout << "✓ Performans testi tamamlandı\n";
}

int main() {
    prepareConsole();
    std::cout << "=== KRUSKAL ALGORİTMASI TEST SUİTİ ===\n\n";
    
    try {
        testBasicFunctionality();
        testEdgeCases();
        testUnionFind();
        testManhattanDistance();
        runPerformanceTest();
        
        std::cout << "\n🎉 Tüm testler başarıyla tamamlandı!\n";
        return 0;
        
    } catch (const std::exception& e) {
        std::cerr << "❌ Test hatası: " << e.what() << std::endl;
        return 1;
    }
}
