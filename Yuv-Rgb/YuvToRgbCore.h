#pragma once

#include <fstream>
#include <string>
#include <vector>

struct YuvFrame {
	std::vector<unsigned char> yData;
	std::vector<unsigned char> uData;
	std::vector<unsigned char> vData;
};

/** @return U ve V düzlemleri için toplam bayt (her biri uvSize/2) */
int yuvUvTotalBytes(int width, int height, int format);

int yuvFrameByteSize(int width, int height, int format);

/** Dosyayı okuyup tüm frame'leri doldurur; boyut uyumsuzsa false */
bool yuvReadAllFrames(const std::string& path, int width, int height, int format,
	std::vector<YuvFrame>& outFrames, std::string& errorOut);

/** RGB sıralı, boyut width*height*3 */
void yuvFrameToRgb(const YuvFrame& frame, int width, int height, int format,
	std::vector<unsigned char>& rgbOut);
