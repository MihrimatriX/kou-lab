#pragma once

#include "modern_kruskal.hpp"
#include <SFML/Graphics.hpp>
#include <cstdlib>
#include <filesystem>
#include <optional>
#include <system_error>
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
        sf::Color normalEdgeColor = sf::Color(128, 128, 128);
        sf::Color backgroundColor = sf::Color::White;
        sf::Color textColor = sf::Color::Black;
        
        // Tamsayı ekran koordinatından SFML vektörü
        static sf::Vector2f position(int x, int y) {
            return {static_cast<float>(x), static_cast<float>(y)};
        }
        
        void setupWindow() {
            window.create(sf::VideoMode({WINDOW_WIDTH, WINDOW_HEIGHT}), 
                        "Kruskal Algorithm - Minimum Spanning Tree");
            window.setFramerateLimit(60);
        }
        
        void loadFont() {
            // Önce exe'nin yanındaki font, yoksa Windows'un kendi fontu
            const char* windows = std::getenv("SystemRoot");
            const std::string fonts = std::string(windows ? windows : "") + "/Fonts/";
            for (const std::string& path : {std::string("arial.ttf"), fonts + "arial.ttf", fonts + "segoeui.ttf"}) {
                std::error_code error;
                if (std::filesystem::exists(path, error) && font.openFromFile(path)) {
                    return;
                }
            }
            std::cout << "Uyarı: Font yüklenemedi, yazılar görünmeyecek.\n";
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
                node.setPosition(position(screenX - NODE_RADIUS, screenY - NODE_RADIUS));
                
                nodeShapes.push_back(node);
                
                // Düğüm etiketi
                sf::Text label(font);
                label.setString("D" + std::to_string(i));
                label.setCharacterSize(14);
                label.setFillColor(textColor);
                label.setPosition(position(screenX - 10, screenY - 8));
                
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
            if (edge.from >= static_cast<int>(nodes.size()) || edge.to >= static_cast<int>(nodes.size())) return;
            
            Point from = nodes[edge.from];
            Point to = nodes[edge.to];
            
            int fromX = from.x * GRID_SIZE + OFFSET_X;
            int fromY = from.y * GRID_SIZE + OFFSET_Y;
            int toX = to.x * GRID_SIZE + OFFSET_X;
            int toY = to.y * GRID_SIZE + OFFSET_Y;
            
            // Kenar çizgisi
            sf::RectangleShape line;
            float dx = static_cast<float>(toX - fromX);
            float dy = static_cast<float>(toY - fromY);
            float length = std::sqrt(dx * dx + dy * dy);
            line.setSize(sf::Vector2f(length, thickness));
            line.setFillColor(color);
            
            // Açı hesapla
            line.setRotation(sf::radians(std::atan2(dy, dx)));
            line.setPosition(position(fromX, fromY));
            
            edgeShapes.push_back(line);
            
            // Kenar ağırlığı etiketi
            sf::Text weightLabel(font);
            weightLabel.setString(std::to_string(edge.weight));
            weightLabel.setCharacterSize(10);
            weightLabel.setFillColor(color);
            weightLabel.setPosition(position((fromX + toX) / 2, (fromY + toY) / 2));
            
            edgeLabels.push_back(weightLabel);
        }
        
        void drawGrid() {
            sf::RectangleShape line;
            line.setFillColor(sf::Color(200, 200, 200));
            
            // Dikey çizgiler
            for (int x = 0; x <= 20; ++x) {
                line.setSize(sf::Vector2f(1, 20 * GRID_SIZE));
                line.setPosition(position(x * GRID_SIZE + OFFSET_X, OFFSET_Y));
                window.draw(line);
            }
            
            // Yatay çizgiler
            for (int y = 0; y <= 20; ++y) {
                line.setSize(sf::Vector2f(20 * GRID_SIZE, 1));
                line.setPosition(position(OFFSET_X, y * GRID_SIZE + OFFSET_Y));
                window.draw(line);
            }
        }
        
        void drawInfo(const KruskalMST& mst) {
            sf::Text info(font);
            info.setCharacterSize(16);
            info.setFillColor(textColor);
            
            std::string infoText = "Düğüm Sayısı: " + std::to_string(mst.getNodeCount()) + 
                                 "\nMST Ağırlığı: " + std::to_string(mst.getTotalWeight()) + " birim";
            
            info.setString(sf::String::fromUtf8(infoText.begin(), infoText.end()));
            info.setPosition(position(WINDOW_WIDTH - 300, 20));
            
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
                while (const std::optional event = window.pollEvent()) {
                    if (event->is<sf::Event::Closed>()) {
                        window.close();
                    }
                    if (const auto* key = event->getIf<sf::Event::KeyPressed>()) {
                        if (key->code == sf::Keyboard::Key::Escape) {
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
