#include "YuvToRgbCore.h"

#include <cmath>

static int calculateUvSize(int img_width, int img_height, int img_format)
{
	const int ySize = img_width * img_height;
	switch (img_format) {
	case 0:
		return ySize * 2;
	case 1:
		return ySize;
	case 2:
		return ySize / 2;
	default:
		return 0;
	}
}

int yuvUvTotalBytes(int width, int height, int format)
{
	return calculateUvSize(width, height, format);
}

int yuvFrameByteSize(int width, int height, int format)
{
	return width * height + calculateUvSize(width, height, format);
}

static void getUvValue(const YuvFrame& frame, int img_width, int img_format,
	int x, int y, int& u, int& v)
{
	switch (img_format) {
	case 0: {
		int idx = y * img_width + x;
		if (idx < static_cast<int>(frame.uData.size())) {
			u = static_cast<int>(frame.uData[idx]);
			v = static_cast<int>(frame.vData[idx]);
		} else {
			u = v = 128;
		}
		break;
	}
	case 1: {
		int ux = x / 2;
		int idx = y * (img_width / 2) + ux;
		if (idx < static_cast<int>(frame.uData.size())) {
			u = static_cast<int>(frame.uData[idx]);
			v = static_cast<int>(frame.vData[idx]);
		} else {
			u = v = 128;
		}
		break;
	}
	case 2: {
		int ux = x / 2;
		int uy = y / 2;
		int idx = uy * (img_width / 2) + ux;
		if (idx < static_cast<int>(frame.uData.size())) {
			u = static_cast<int>(frame.uData[idx]);
			v = static_cast<int>(frame.vData[idx]);
		} else {
			u = v = 128;
		}
		break;
	}
	default:
		u = v = 128;
		break;
	}
}

static void yuvToRgbPixel(int y, int u, int v, int& r, int& g, int& b)
{
	auto clamp = [](int val, int lo, int hi) -> int {
		return (val < lo) ? lo : ((val > hi) ? hi : val);
	};
	y = clamp(y, 0, 255);
	u = clamp(u, 0, 255);
	v = clamp(v, 0, 255);

	double yVal = static_cast<double>(y);
	double uVal = static_cast<double>(u) - 128.0;
	double vVal = static_cast<double>(v) - 128.0;

	r = static_cast<int>(std::round(yVal + 1.402 * vVal));
	g = static_cast<int>(std::round(yVal - 0.344136 * uVal - 0.714136 * vVal));
	b = static_cast<int>(std::round(yVal + 1.772 * uVal));

	r = clamp(r, 0, 255);
	g = clamp(g, 0, 255);
	b = clamp(b, 0, 255);
}

static void readYuvData(std::ifstream& ifs, int img_width, int img_height, int img_format,
	int frameCount, std::vector<YuvFrame>& yuvFrames)
{
	const int ySize = img_width * img_height;
	const int uvSize = calculateUvSize(img_width, img_height, img_format);

	for (int i = 0; i < frameCount; i++) {
		YuvFrame& frame = yuvFrames[i];
		frame.yData.resize(ySize);
		ifs.read(reinterpret_cast<char*>(frame.yData.data()), ySize);
		frame.uData.resize(uvSize / 2);
		frame.vData.resize(uvSize / 2);
		ifs.read(reinterpret_cast<char*>(frame.uData.data()), uvSize / 2);
		ifs.read(reinterpret_cast<char*>(frame.vData.data()), uvSize / 2);
	}
}

bool yuvReadAllFrames(const std::string& path, int width, int height, int format,
	std::vector<YuvFrame>& outFrames, std::string& errorOut)
{
	if (width <= 0 || height <= 0) {
		errorOut = "Gecersiz genislik veya yukseklik.";
		return false;
	}
	// Boyut carpimlari int ile yapiliyor: 16384 x 16384 x 3 sinirin altinda kalir.
	if (width > 16384 || height > 16384) {
		errorOut = "Genislik ve yukseklik en fazla 16384 olabilir.";
		return false;
	}
	if (format < 0 || format > 2) {
		errorOut = "Gecersiz format. 0, 1 veya 2 olmali.";
		return false;
	}

	std::ifstream ifs(path, std::ios::binary);
	if (!ifs.is_open()) {
		errorOut = "Dosya acilamadi: " + path;
		return false;
	}

	ifs.seekg(0, std::ios_base::end);
	const std::streamoff fileOff = ifs.tellg();
	ifs.seekg(0);
	const long long fileSize = static_cast<long long>(fileOff);

	const int frameSize = yuvFrameByteSize(width, height, format);
	if (fileSize <= 0) {
		errorOut = "Dosya bos: " + path;
		return false;
	}
	if (frameSize == 0 || fileSize % static_cast<long long>(frameSize) != 0) {
		errorOut = "Dosya boyutu uyumsuz. Beklenen frame boyutu: " + std::to_string(frameSize)
			+ ", dosya: " + std::to_string(fileSize);
		return false;
	}

	const int frameNumber = static_cast<int>(fileSize / static_cast<long long>(frameSize));
	outFrames.clear();
	outFrames.resize(frameNumber);
	readYuvData(ifs, width, height, format, frameNumber, outFrames);
	if (!ifs) {
		errorOut = "YUV okuma hatasi.";
		return false;
	}
	return true;
}

void yuvFrameToRgb(const YuvFrame& frame, int img_width, int img_height, int img_format,
	std::vector<unsigned char>& rgbOut)
{
	rgbOut.resize(static_cast<size_t>(img_width) * static_cast<size_t>(img_height) * 3u);
	size_t p = 0;
	for (int y = 0; y < img_height; y++) {
		for (int x = 0; x < img_width; x++) {
			int yIdx = y * img_width + x;
			int yValue = static_cast<int>(frame.yData[static_cast<size_t>(yIdx)]);
			int uValue, vValue;
			getUvValue(frame, img_width, img_format, x, y, uValue, vValue);
			int r, g, b;
			yuvToRgbPixel(yValue, uValue, vValue, r, g, b);
			rgbOut[p++] = static_cast<unsigned char>(r);
			rgbOut[p++] = static_cast<unsigned char>(g);
			rgbOut[p++] = static_cast<unsigned char>(b);
		}
	}
}
