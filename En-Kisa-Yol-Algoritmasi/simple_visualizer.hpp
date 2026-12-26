#pragma once

#include "modern_kruskal.hpp"
#include <iostream>
#include <vector>
#include <iomanip>

namespace KruskalAlgorithm {

    class SimpleVisualizer {
    private:
        static constexpr int GRID_SIZE = 21; // 0-20 arası koordinatlar için
        static constexpr char NODE_CHAR = 'O';
        static constexpr char MST_EDGE_CHAR = '=';
        static constexpr char NORMAL_EDGE_CHAR = '-';
        static constexpr char EMPTY_CHAR = '.';
        
        std::vector<std::vector<char>> grid;
        
        void initializeGrid() {
            grid.assign(GRID_SIZE, std::vector<char>(GRID_SIZE, EMPTY_CHAR));
        }
        
        void drawNodes(const std::vector<Point>& nodes) {
            for (size_t i = 0; i < nodes.size(); ++i) {
                if (isValidCoordinate(nodes[i])) {
                    grid[nodes[i].y][nodes[i].x] = NODE_CHAR;
                }
            }
        }
        
        void drawEdges(const std::vector<Edge>& edges, const std::vector<Point>& nodes, 
                      const std::vector<Edge>& mstEdges) {
            // MST olmayan kenarları çiz
            for (const auto& edge : edges) {
                if (isMSTEdge(edge, mstEdges)) continue;
                drawEdge(edge, nodes, NORMAL_EDGE_CHAR);
            }
            
            // MST kenarlarını çiz
            for (const auto& edge : mstEdges) {
                drawEdge(edge, nodes, MST_EDGE_CHAR);
            }
        }
        
        void drawEdge(const Edge& edge, const std::vector<Point>& nodes, char edgeChar) {
            if (edge.from >= static_cast<int>(nodes.size()) || edge.to >= static_cast<int>(nodes.size())) return;
            
            Point from = nodes[edge.from];
            Point to = nodes[edge.to];
            
            if (!isValidCoordinate(from) || !isValidCoordinate(to)) return;
            
            // Bresenham line algorithm kullanarak çizgi çiz
            drawLine(from, to, edgeChar);
        }
        
        void drawLine(const Point& from, const Point& to, char lineChar) {
            int x0 = from.x, y0 = from.y;
            int x1 = to.x, y1 = to.y;
            
            int dx = abs(x1 - x0);
            int dy = abs(y1 - y0);
            int sx = (x0 < x1) ? 1 : -1;
            int sy = (y0 < y1) ? 1 : -1;
            int err = dx - dy;
            
            while (true) {
                if (isValidCoordinate(Point(x0, y0))) {
                    if (grid[y0][x0] == EMPTY_CHAR || grid[y0][x0] == NORMAL_EDGE_CHAR) {
                        grid[y0][x0] = lineChar;
                    }
                }
                
                if (x0 == x1 && y0 == y1) break;
                
                int e2 = 2 * err;
                if (e2 > -dy) {
                    err -= dy;
                    x0 += sx;
                }
                if (e2 < dx) {
                    err += dx;
                    y0 += sy;
                }
            }
        }
        
        bool isValidCoordinate(const Point& p) const {
            return p.x >= 0 && p.x < GRID_SIZE && p.y >= 0 && p.y < GRID_SIZE;
        }
        
        bool isMSTEdge(const Edge& edge, const std::vector<Edge>& mstEdges) const {
            for (const auto& mstEdge : mstEdges) {
                if ((edge.from == mstEdge.from && edge.to == mstEdge.to) ||
                    (edge.from == mstEdge.to && edge.to == mstEdge.from)) {
                    return true;
                }
            }
            return false;
        }
        
        void printGrid() const {
            std::cout << "\n=== GÖRSEL GÖSTERİM ===\n";
            std::cout << "Açıklama:\n";
            std::cout << "  " << NODE_CHAR << " = Düğüm\n";
            std::cout << "  " << MST_EDGE_CHAR << " = MST kenarı\n";
            std::cout << "  " << NORMAL_EDGE_CHAR << " = Diğer kenar\n";
            std::cout << "  " << EMPTY_CHAR << " = Boş alan\n\n";
            
            // Y ekseni etiketleri
            std::cout << "Y\\X ";
            for (int x = 0; x < GRID_SIZE; ++x) {
                std::cout << std::setw(2) << x;
            }
            std::cout << "\n";
            
            for (int y = GRID_SIZE - 1; y >= 0; --y) {
                std::cout << std::setw(2) << y << "  ";
                for (int x = 0; x < GRID_SIZE; ++x) {
                    std::cout << " " << grid[y][x];
                }
                std::cout << "\n";
            }
            std::cout << "\n";
        }
        
    public:
        void visualize(const KruskalMST& mst) {
            const auto& nodes = mst.getNodes();
            const auto& mstEdges = mst.getMSTEdges();
            
            initializeGrid();
            drawNodes(nodes);
            
            // Tüm kenarları oluştur
            std::vector<Edge> allEdges;
            for (size_t i = 0; i < nodes.size(); ++i) {
                for (size_t j = i + 1; j < nodes.size(); ++j) {
                    int weight = nodes[i].manhattanDistance(nodes[j]);
                    allEdges.emplace_back(i, j, weight, 0);
                }
            }
            
            drawEdges(allEdges, nodes, mstEdges);
            printGrid();
        }
    };

} // namespace KruskalAlgorithm
