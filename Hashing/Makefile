CXX = g++
CXXFLAGS = -std=c++11 -O2 -s -Wall
TARGET = hashing_prolab
SOURCE = prolab_optimized.cpp

all: $(TARGET)

$(TARGET): $(SOURCE)
	$(CXX) $(CXXFLAGS) -o $(TARGET) $(SOURCE)

clean:
	rm -f $(TARGET) $(TARGET).exe

run: $(TARGET)
	./$(TARGET)

.PHONY: all clean run
