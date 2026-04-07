# Java Robot Simulasyon Projesi - Makefile

# Değişkenler
JAVA_SRC = src/prolab1/pkg3/*.java
BUILD_DIR = build/classes
MAIN_CLASS = prolab1.pkg3.ProLab13
JAVAC = javac -encoding UTF-8
JAVA = java -Dfile.encoding=UTF-8

# Varsayılan hedef
all: compile run

# Derleme
compile:
	@echo "========================================"
	@echo "   Java Robot Simulasyon Projesi"
	@echo "========================================"
	@echo ""
	@echo "Proje derleniyor..."
	@mkdir -p $(BUILD_DIR)
	@$(JAVAC) -d $(BUILD_DIR) -cp src $(JAVA_SRC)
	@echo "Derleme başarılı!"
	@echo ""

# Çalıştırma
run: compile
	@echo "Proje çalıştırılıyor..."
	@echo "========================================"
	@$(JAVA) -cp $(BUILD_DIR) $(MAIN_CLASS)

# Temizleme
clean:
	@echo "Build dosyaları temizleniyor..."
	@rm -rf build/
	@echo "Temizleme tamamlandı!"

# Yardım
help:
	@echo "Kullanılabilir komutlar:"
	@echo "  make        - Projeyi derle ve çalıştır"
	@echo "  make compile- Sadece derle"
	@echo "  make run    - Sadece çalıştır (önce derleme gerekli)"
	@echo "  make clean  - Build dosyalarını temizle"
	@echo "  make help   - Bu yardım mesajını göster"

.PHONY: all compile run clean help

