#pragma once

#include "modern_kruskal.hpp"
#include <SFML/Graphics.hpp>
#include <memory>
#include <vector>
#include <string>

namespace KruskalAlgorithm {

    class GraphicsVisualizer {
    private:
        sf::RenderWindow window;
        sf::Font font;
        std::vector<sf::CircleShape> nodeShapes;
        std::vector<sf::Text> nodeLabels;
        std::vector<sf::RectangleShape> edgeShapes;
        std::vector<sf::Text> edgeLabels;
        
        static constexpr int WINDOW_WIDTH = 1200;
        static constexpr int WINDOW_HEIGHT = 800;
        static constexpr int NODE_RADIUS = 20;
        static constexpr int GRID_SIZE = 25;
        static constexpr int OFFSET_X = 50;
        static constexpr int OFFSET_Y = 50;
        
        sf::Color nodeColor = sf::Color::Blue;
        sf::Color mstEdgeColor = sf::Color::Red;
        sf::Color normalEdgeColor = sf::Color::Gray;
        sf::Color backgroundColor = sf::Color::White;
        sf::Color textColor = sf::Color::Black;
        
        void setupWindow() {
            window.create(sf::VideoMode(WINDOW_WIDTH, WINDOW_HEIGHT), 
                        "Kruskal Algorithm - Minimum Spanning Tree");
            window.setFramerateLimit(60);
        }
        
        void loadFont() {
            if (!font.loadFromFile("arial.ttf")) {
                // Fallback font oluştur
                std::cout << "Uyarı: Font yüklenemedi, varsayılan font kullanılıyor.\n";
            }
        }
        
        void createNodeShapes(const std::vector<Point>& nodes) {
            nodeShapes.clear();
            nodeLabels.clear();
            
            for (size_t i = 0; i < nodes.size(); ++i) {
                // Düğüm şekli
                sf::CircleShape node(NODE_RADIUS);
                node.setFillColor(nodeColor);
                node.setOutlineColor(sf::Color::Black);
                node.setOutlineThickness(2);
                
                // Koordinatları ekran koordinatlarına çevir
                int screenX = nodes[i].x * GRID_SIZE + OFFSET_X;
                int screenY = nodes[i].y * GRID_SIZE + OFFSET_Y;
                node.setPosition(screenX - NODE_RADIUS, screenY - NODE_RADIUS);
                
                nodeShapes.push_back(node);
                
                // Düğüm etiketi
                sf::Text label;
                label.setFont(font);
                label.setString("D" + std::to_string(i));
                label.setCharacterSize(14);
                label.setFillColor(textColor);
                label.setPosition(screenX - 10, screenY - 8);
                
                nodeLabels.push_back(label);
            }
        }
        
        void createEdgeShapes(const std::vector<Edge>& allEdges, 
                             const std::vector<Edge>& mstEdges,
                             const std::vector<Point>& nodes) {
            edgeShapes.clear();
            edgeLabels.clear();
            
            // Tüm kenarları çiz (gri)
            for (const auto& edge : allEdges) {
                if (edge.from != edge.to) { // Self-loop'ları atla
                    createEdgeShape(edge, nodes, normalEdgeColor, 1.0f);
                }
            }
            
            // MST kenarlarını çiz (kırmızı ve kalın)
            for (const auto& edge : mstEdges) {
                createEdgeShape(edge, nodes, mstEdgeColor, 3.0f);
            }
        }
        
        void createEdgeShape(const Edge& edge, const std::vector<Point>& nodes, 
                           sf::Color color, float thickness) {
            if (edge.from >= nodes.size() || edge.to >= nodes.size()) return;
            
            Point from = nodes[edge.from];
            Point to = nodes[edge.to];
            
            int fromX = from.x * GRID_SIZE + OFFSET_X;
            int fromY = from.y * GRID_SIZE + OFFSET_Y;
            int toX = to.x * GRID_SIZE + OFFSET_X;
            int toY = to.y * GRID_SIZE + OFFSET_Y;
            
            // Kenar çizgisi
            sf::RectangleShape line;
            float length = std::sqrt((toX - fromX) * (toX - fromX) + (toY - fromY) * (toY - fromY));
            line.setSize(sf::Vector2f(length, thickness));
            line.setFillColor(color);
            
            // Açı hesapla
            float angle = std::atan2(toY - fromY, toX - fromX) * 180.0f / 3.14159f;
            line.setRotation(angle);
            line.setPosition(fromX, fromY);
            
            edgeShapes.push_back(line);
            
            // Kenar ağırlığı etiketi
            sf::Text weightLabel;
            weightLabel.setFont(font);
            weightLabel.setString(std::to_string(edge.weight));
            weightLabel.setCharacterSize(10);
            weightLabel.setFillColor(color);
            weightLabel.setPosition((fromX + toX) / 2, (fromY + toY) / 2);
            
            edgeLabels.push_back(weightLabel);
        }
        
        void drawGrid() {
            sf::RectangleShape line;
            line.setFillColor(sf::Color(200, 200, 200));
            
            // Dikey çizgiler
            for (int x = 0; x <= 20; ++x) {
                line.setSize(sf::Vector2f(1, 20 * GRID_SIZE));
                line.setPosition(x * GRID_SIZE + OFFSET_X, OFFSET_Y);
                window.draw(line);
            }
            
            // Yatay çizgiler
            for (int y = 0; y <= 20; ++y) {
                line.setSize(sf::Vector2f(20 * GRID_SIZE, 1));
                line.setPosition(OFFSET_X, y * GRID_SIZE + OFFSET_Y);
                window.draw(line);
            }
        }
        
        void drawInfo(const KruskalMST& mst) {
            sf::Text info;
            info.setFont(font);
            info.setCharacterSize(16);
            info.setFillColor(textColor);
            
            std::string infoText = "Düğüm Sayısı: " + std::to_string(mst.getNodeCount()) + 
                                 "\nMST Ağırlığı: " + std::to_string(mst.getTotalWeight()) + " birim";
            
            info.setString(infoText);
            info.setPosition(WINDOW_WIDTH - 300, 20);
            
            window.draw(info);
        }
        
    public:
        GraphicsVisualizer() {
            setupWindow();
            loadFont();
        }
        
        void visualize(const KruskalMST& mst) {
            const auto& nodes = mst.getNodes();
            const auto& mstEdges = mst.getMSTEdges();
            
            // Tüm kenarları oluştur (MST için)
            std::vector<Edge> allEdges;
            for (size_t i = 0; i < nodes.size(); ++i) {
                for (size_t j = i + 1; j < nodes.size(); ++j) {
                    int weight = nodes[i].manhattanDistance(nodes[j]);
                    allEdges.emplace_back(i, j, weight, 0);
                }
            }
            
            createNodeShapes(nodes);
            createEdgeShapes(allEdges, mstEdges, nodes);
            
            while (window.isOpen()) {
                sf::Event event;
                while (window.pollEvent(event)) {
                    if (event.type == sf::Event::Closed) {
                        window.close();
                    }
                    if (event.type == sf::Event::KeyPressed) {
                        if (event.key.code == sf::Keyboard::Escape) {
                            window.close();
                        }
                    }
                }
                
                window.clear(backgroundColor);
                
                // Grid çiz
                drawGrid();
                
                // Kenarları çiz
                for (const auto& edge : edgeShapes) {
                    window.draw(edge);
                }
                
                // Düğümleri çiz
                for (const auto& node : nodeShapes) {
                    window.draw(node);
                }
                
                // Etiketleri çiz
                for (const auto& label : nodeLabels) {
                    window.draw(label);
                }
                
                for (const auto& label : edgeLabels) {
                    window.draw(label);
                }
                
                // Bilgi metnini çiz
                drawInfo(mst);
                
                window.display();
            }
        }
        
        bool isOpen() const {
            return window.isOpen();
        }
    };

} // namespace KruskalAlgorithm
