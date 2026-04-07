# Makefile for Huffman-Deflate Compression Algorithm

CXX = g++
CXXFLAGS = -std=c++11 -Wall -Wextra -O2
LDFLAGS = -s
INCLUDES = -Isrc

# Kaynak dosyalar
SOURCES = src/main.cpp src/deflate.cpp src/huffman.cpp src/fixedhuffman.cpp src/lz77.cpp
OBJECTS = $(SOURCES:.cpp=.o)
TARGET = huffman-deflate

# Varsayılan hedef
all: $(TARGET)

# Executable oluştur
$(TARGET): $(OBJECTS)
	$(CXX) $(CXXFLAGS) $(LDFLAGS) $(INCLUDES) -o $(TARGET) $(OBJECTS)

# Object dosyaları oluştur
%.o: %.cpp
	$(CXX) $(CXXFLAGS) $(INCLUDES) -c $< -o $@

# Temizleme
clean:
	rm -f $(OBJECTS) $(TARGET)
	rm -f output.txt

# Test çalıştır
test: $(TARGET)
	./$(TARGET) input.txt output.txt

# Windows için temizleme
clean-win:
	del /Q src\*.o $(TARGET).exe output.txt 2>nul || exit 0

.PHONY: all clean test clean-win
