/**
 * YUV -> RGB (BT.601) ve BMP kaydi.
 * Kullanim: yuv_rgb_cli <dosya.yuv> <genislik> <yukseklik> <format> [cikis_klasoru]
 * format: 0=4:4:4  1=4:2:2  2=4:2:0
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

int main(int argc, char* argv[])
{
	if (argc < 5 || argc > 6) {
		printUsage(argv[0]);
		return 1;
	}

	const std::string yuvPath = argv[1];
	int width = 0;
	int height = 0;
	int format = 0;
	{
		std::istringstream ws(argv[2]);
		std::istringstream hs(argv[3]);
		std::istringstream fs(argv[4]);
		if (!(ws >> width) || !(hs >> height) || !(fs >> format)) {
			std::cerr << "Gecersiz sayisal arguman.\n";
			return 1;
		}
	}

	std::string outDir = (argc >= 6) ? argv[5] : "frames";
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
