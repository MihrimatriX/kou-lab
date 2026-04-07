#pragma once

#include <cstdint>

struct Lz77Token {
    uint8_t offset_len;
    char c;
};

/** Sıkıştırılmış token dizisi (malloc); free ile serbest bırakın. */
Lz77Token *lz77_encode(const char *text, int byteCount, int *outTokenCount);

/** Açılmış metin (malloc); free ile serbest bırakın. */
char *lz77_decode(const Lz77Token *tokens, int tokenCount, int *outDecodedBytes);
