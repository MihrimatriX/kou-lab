/**
 * YUV -> RGB (BT.601) ve BMP kaydi.
 * Kullanim: yuv_rgb_cli <dosya.yuv> <genislik> <yukseklik> <format> [cikis_klasoru]
 * format: 0=4:4:4  1=4:2:2  2=4:2:0
 * Arguman verilmezse (cift tiklama veya .yuv dosyasini exe'ye birakma) degerleri sorar.
 */

#include "YuvToRgbCore.h"

#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <conio.h>
#endif

namespace fs = std::filesystem;

#pragma pack(push, 1)
struct BitmapFileHeader {
	uint16_t bfType{0x4D42};
	uint32_t bfSize{0};
	uint16_t bfReserved1{0};
	uint16_t bfReserved2{0};
	uint32_t bfOffBits{54};
};

struct BitmapInfoHeader {
	uint32_t biSize{40};
	int32_t biWidth{0};
	int32_t biHeight{0};
	uint16_t biPlanes{1};
	uint16_t biBitCount{24};
	uint32_t biCompression{0};
	uint32_t biSizeImage{0};
	int32_t biXPelsPerMeter{0};
	int32_t biYPelsPerMeter{0};
	uint32_t biClrUsed{0};
	uint32_t biClrImportant{0};
};
#pragma pack(pop)

static bool saveBmp24TopDown(const std::string& path, int width, int height,
	const std::vector<unsigned char>& rgbRgb)
{
	const int rowStride = ((width * 3 + 3) / 4) * 4;
	const uint32_t pixelBytes = static_cast<uint32_t>(rowStride * height);

	BitmapFileHeader fh;
	BitmapInfoHeader ih;
	ih.biWidth = width;
	ih.biHeight = -height;
	ih.biSizeImage = pixelBytes;
	fh.bfSize = 54u + pixelBytes;

	std::vector<unsigned char> rows(static_cast<size_t>(rowStride) * static_cast<size_t>(height));
	for (int y = 0; y < height; y++) {
		unsigned char* row = rows.data() + static_cast<size_t>(y) * static_cast<size_t>(rowStride);
		const unsigned char* src = rgbRgb.data()
			+ static_cast<size_t>(y) * static_cast<size_t>(width) * 3u;
		for (int x = 0; x < width; x++) {
			row[x * 3 + 0] = src[x * 3 + 2];
			row[x * 3 + 1] = src[x * 3 + 1];
			row[x * 3 + 2] = src[x * 3 + 0];
		}
		for (int x = width * 3; x < rowStride; x++) {
			row[x] = 0;
		}
	}

	std::ofstream out(path, std::ios::binary);
	if (!out) {
		return false;
	}
	out.write(reinterpret_cast<const char*>(&fh), sizeof(fh));
	out.write(reinterpret_cast<const char*>(&ih), sizeof(ih));
	out.write(reinterpret_cast<const char*>(rows.data()), rows.size());
	return static_cast<bool>(out);
}

static void printUsage(const char* argv0)
{
	std::cerr
		<< "Kullanim:\n  " << argv0
		<< " <yuv_dosyasi> <genislik> <yukseklik> <format> [cikis_klasoru]\n\n"
		<< "format: 0 = 4:4:4, 1 = 4:2:2, 2 = 4:2:0\n"
		<< "cikis_klasoru: varsayilan \"frames\"\n";
}

/** Bir satir okur; Turkce harfli yollar icin Windows konsolunda UTF-16 okuyup program kod sayfasina cevirir (manifestli exe'de UTF-8). */
static std::string readLine()
{
	std::string line;
#ifdef _WIN32
	HANDLE in = GetStdHandle(STD_INPUT_HANDLE);
	DWORD mode = 0;
	if (GetConsoleMode(in, &mode)) {
		wchar_t buf[2048];
		DWORD count = 0;
		if (ReadConsoleW(in, buf, 2048, &count, nullptr) && count > 0) {
			const int size = WideCharToMultiByte(CP_ACP, 0, buf, static_cast<int>(count), nullptr, 0, nullptr, nullptr);
			line.resize(static_cast<size_t>(size));
			WideCharToMultiByte(CP_ACP, 0, buf, static_cast<int>(count), line.data(), size, nullptr, nullptr);
		}
	} else
#endif
	{
		std::getline(std::cin, line);
	}
	const char* bosluk = " \t\r\n\""; // surukle-birak yolu tirnak icinde yazar
	const size_t bas = line.find_first_not_of(bosluk);
	if (bas == std::string::npos) {
		return "";
	}
	return line.substr(bas, line.find_last_not_of(bosluk) - bas + 1);
}

static std::string ask(const std::string& soru, const std::string& varsayilan)
{
	std::cout << soru << " [varsayilan " << varsayilan << "]: " << std::flush;
	const std::string cevap = readLine();
	return cevap.empty() ? varsayilan : cevap;
}

static int run(int argc, char* argv[])
{
	std::string yuvPath, widthText, heightText, formatText;
	std::string outDir = "frames";
	if (argc <= 2) {
		if (argc == 2) {
			yuvPath = argv[1];
			std::cout << "YUV dosyasi: " << yuvPath << "\n";
		} else {
			std::cout << ".yuv dosyasini bu pencereye surukleyip birakabilir veya yolu yazabilirsiniz.\n"
				<< "YUV dosyasi yolu: " << std::flush;
			yuvPath = readLine();
		}
		if (yuvPath.empty()) {
			std::cout << "Iptal.\n";
			return 1;
		}
		widthText = ask("Genislik", "1920");
		heightText = ask("Yukseklik", "1080");
		formatText = ask("Format 0=4:4:4  1=4:2:2  2=4:2:0", "2");
		outDir = ask("Cikis klasoru", outDir);
	} else if (argc == 5 || argc == 6) {
		yuvPath = argv[1];
		widthText = argv[2];
		heightText = argv[3];
		formatText = argv[4];
		if (argc == 6) {
			outDir = argv[5];
		}
	} else {
		printUsage(argv[0]);
		return 1;
	}

	int width = 0;
	int height = 0;
	int format = 0;
	{
		std::istringstream ws(widthText);
		std::istringstream hs(heightText);
		std::istringstream fs(formatText);
		if (!(ws >> width) || !(hs >> height) || !(fs >> format)) {
			std::cerr << "Gecersiz sayisal arguman.\n";
			return 1;
		}
	}

	std::error_code ec;
	fs::create_directories(outDir, ec);
	if (ec) {
		std::cerr << "Klasor olusturulamadi: " << outDir << " — " << ec.message() << "\n";
		return 1;
	}

	std::vector<YuvFrame> frames;
	std::string err;
	if (!yuvReadAllFrames(yuvPath, width, height, format, frames, err)) {
		std::cerr << err << "\n";
		return 1;
	}

	std::cout << "Frame sayisi: " << frames.size() << "\n";
	std::vector<unsigned char> rgb;
	for (size_t i = 0; i < frames.size(); i++) {
		yuvFrameToRgb(frames[i], width, height, format, rgb);
		std::ostringstream name;
		name << outDir << "/frame_" << std::setw(5) << std::setfill('0') << i << ".bmp";
		const std::string path = name.str();
		if (!saveBmp24TopDown(path, width, height, rgb)) {
			std::cerr << "BMP yazilamadi: " << path << "\n";
			return 1;
		}
		if ((i + 1) % 25 == 0 || i + 1 == frames.size()) {
			std::cout << "  " << (i + 1) << " / " << frames.size() << " frame\n";
		}
	}

	std::cout << "Tamamlandi. BMP dosyalari: " << fs::absolute(outDir).string() << "\n";
	return 0;
}

int main(int argc, char* argv[])
{
#ifdef _WIN32
	SetConsoleOutputCP(CP_UTF8);
#endif
	int result = 1;
	try {
		result = run(argc, argv);
	} catch (const std::exception& e) {
		// Butun kareler bellege alinir: cok buyuk dosyada bellek yetmeyebilir.
		std::cerr << "Hata: " << e.what() << "\n";
	}
#ifdef _WIN32
	// Cift tiklamayla acildiysa mesajlar okunmadan pencere kapanmasin.
	DWORD pid = 0;
	if (GetConsoleProcessList(&pid, 1) == 1) {
		std::cout << "\nKapatmak icin bir tusa basin..." << std::flush;
		_getch();
	}
#endif
	return result;
}
