#pragma once

#include <vector>
#include <algorithm>
#include <iostream>
#include <iomanip>
#include <cmath>
#include <stdexcept>
#include <string>

#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

namespace KruskalAlgorithm {

    // Windows konsolunda Türkçe karakterler (UTF-8) doğru görünsün
    inline void prepareConsole() {
#ifdef _WIN32
        SetConsoleOutputCP(CP_UTF8);
#endif
    }

    // Koordinat yapısı
    struct Point {
        int x, y;
        
        Point(int x = 0, int y = 0) : x(x), y(y) {}
        
        // Manhattan mesafesi hesaplama
        int manhattanDistance(const Point& other) const {
            return std::abs(x - other.x) + std::abs(y - other.y);
        }
        
        // Eşitlik operatörü
        bool operator==(const Point& other) const {
            return x == other.x && y == other.y;
        }
    };

    // Kenar yapısı
    struct Edge {
        int from, to;
        int weight;
        int index;
        
        Edge(int from = 0, int to = 0, int weight = 0, int index = 0) 
            : from(from), to(to), weight(weight), index(index) {}
        
        // Sıralama için karşılaştırma operatörü
        bool operator<(const Edge& other) const {
            return weight < other.weight;
        }
    };

    // Union-Find veri yapısı (Disjoint Set Union)
    class UnionFind {
    private:
        std::vector<int> parent;
        std::vector<int> rank;
        
    public:
        explicit UnionFind(int n) : parent(n), rank(n, 0) {
            for (int i = 0; i < n; ++i) {
                parent[i] = i;
            }
        }
        
        int find(int x) {
            if (parent[x] != x) {
                parent[x] = find(parent[x]); // Path compression
            }
            return parent[x];
        }
        
        bool unite(int x, int y) {
            int rootX = find(x);
            int rootY = find(y);
            
            if (rootX == rootY) {
                return false; // Zaten aynı kümede
            }
            
            // Union by rank
            if (rank[rootX] < rank[rootY]) {
                parent[rootX] = rootY;
            } else if (rank[rootX] > rank[rootY]) {
                parent[rootY] = rootX;
            } else {
                parent[rootY] = rootX;
                rank[rootX]++;
            }
            
            return true;
        }
        
        bool connected(int x, int y) {
            return find(x) == find(y);
        }
    };

    // Ana Kruskal sınıfı
    class KruskalMST {
    private:
        std::vector<Point> nodes;
        std::vector<Edge> edges;
        std::vector<Edge> mstEdges;
        int totalWeight;
        
        void generateEdges() {
            edges.clear();
            int edgeIndex = 0;
            
            for (int i = 0; i < static_cast<int>(nodes.size()); ++i) {
                for (int j = 0; j < static_cast<int>(nodes.size()); ++j) {
                    if (i != j) {
                        int weight = nodes[i].manhattanDistance(nodes[j]);
                        edges.emplace_back(i, j, weight, edgeIndex++);
                    }
                }
            }
        }
        
    public:
        KruskalMST() : totalWeight(0) {}
        
        // Düğüm ekleme
        void addNode(const Point& point) {
            // Aynı koordinatta düğüm var mı kontrol et
            for (const auto& node : nodes) {
                if (node == point) {
                    throw std::invalid_argument("Bu koordinatta zaten bir düğüm mevcut!");
                }
            }
            nodes.push_back(point);
        }
        
        // Düğüm sayısını getir
        size_t getNodeCount() const {
            return nodes.size();
        }
        
        // Kruskal algoritmasını çalıştır
        void findMST() {
            if (nodes.size() < 2) {
                throw std::runtime_error("En az 2 düğüm gerekli!");
            }
            
            generateEdges();
            
            // Kenarları ağırlığa göre sırala
            std::sort(edges.begin(), edges.end());
            
            UnionFind uf(nodes.size());
            mstEdges.clear();
            totalWeight = 0;
            
            for (const auto& edge : edges) {
                if (uf.unite(edge.from, edge.to)) {
                    mstEdges.push_back(edge);
                    totalWeight += edge.weight;
                    
                    // MST tamamlandı mı kontrol et
                    if (mstEdges.size() == nodes.size() - 1) {
                        break;
                    }
                }
            }
        }
        
        // Sonuçları yazdır
        void printResults() const {
            std::cout << "\n=== KRUSKAL ALGORİTMASI SONUÇLARI ===\n";
            std::cout << "Düğüm Sayısı: " << nodes.size() << "\n";
            std::cout << "MST Kenar Sayısı: " << mstEdges.size() << "\n";
            std::cout << "Toplam Ağırlık: " << totalWeight << " birim\n\n";
            
            std::cout << "MST Kenarları:\n";
            std::cout << std::setw(8) << "Kenar" << std::setw(12) << "Ağırlık" << std::setw(20) << "Koordinatlar\n";
            std::cout << std::string(40, '-') << "\n";
            
            for (const auto& edge : mstEdges) {
                std::cout << "D" << edge.from << "-D" << edge.to 
                         << std::setw(8) << edge.weight << " birim"
                         << std::setw(15) << "(" << nodes[edge.from].x << "," << nodes[edge.from].y 
                         << ") -> (" << nodes[edge.to].x << "," << nodes[edge.to].y << ")\n";
            }
        }
        
        // Tüm kenarları yazdır (sıralı)
        void printAllEdges() const {
            std::cout << "\n=== TÜM KENARLAR (SIRALI) ===\n";
            std::cout << std::setw(8) << "Kenar" << std::setw(12) << "Ağırlık" << std::setw(20) << "Koordinatlar\n";
            std::cout << std::string(40, '-') << "\n";
            
            for (const auto& edge : edges) {
                std::cout << "D" << edge.from << "-D" << edge.to 
                         << std::setw(8) << edge.weight << " birim"
                         << std::setw(15) << "(" << nodes[edge.from].x << "," << nodes[edge.from].y 
                         << ") -> (" << nodes[edge.to].x << "," << nodes[edge.to].y << ")\n";
            }
        }
        
        // Düğümleri yazdır
        void printNodes() const {
            std::cout << "\n=== DÜĞÜMLER ===\n";
            std::cout << std::setw(6) << "Düğüm" << std::setw(15) << "Koordinatlar\n";
            std::cout << std::string(25, '-') << "\n";
            
            for (size_t i = 0; i < nodes.size(); ++i) {
                std::cout << "D" << i << std::setw(10) << "(" << nodes[i].x << "," << nodes[i].y << ")\n";
            }
        }
        
        // MST kenarlarını getir
        const std::vector<Edge>& getMSTEdges() const {
            return mstEdges;
        }
        
        // Toplam ağırlığı getir
        int getTotalWeight() const {
            return totalWeight;
        }
        
        // Düğümleri getir
        const std::vector<Point>& getNodes() const {
            return nodes;
        }
    };

    // Input validation yardımcı fonksiyonları
    class InputValidator {
    public:
        static bool isValidCoordinate(int value) {
            return value >= 0 && value <= 20;
        }
        
        static bool isValidNodeCount(int count) {
            return count >= 2 && count <= 100; // 100 ile sınırladık
        }
        
        static int getValidInput(const std::string& prompt, int min, int max) {
            int value;
            std::string input;
            
            while (true) {
                std::cout << prompt;
                if (!std::getline(std::cin, input)) {
                    throw std::runtime_error("Girdi sona erdi!"); // yoksa sonsuz döngü olur
                }
                
                try {
                    value = std::stoi(input);
                    if (value >= min && value <= max) {
                        return value;
                    } else {
                        std::cout << "Hata: Lütfen " << min << " ile " << max << " arasında bir değer girin.\n";
                    }
                } catch (const std::exception&) {
                    std::cout << "Hata: Geçerli bir sayı girin.\n";
                }
            }
        }
    };

} // namespace KruskalAlgorithm
