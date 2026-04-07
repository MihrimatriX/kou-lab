#include "lz77core.h"

#include <cstdlib>

#define OFFSETBITS 5
#define LENGTHBITS (8 - OFFSETBITS)
#define OFFSETMASK ((1 << (OFFSETBITS)) - 1)
#define LENGTHMASK ((1 << (LENGTHBITS)) - 1)
#define GETOFFSET(x) ((x) >> LENGTHBITS)
#define GETLENGTH(x) ((x) & LENGTHMASK)
#define OFFSETLENGTH(x, y) (((x) << LENGTHBITS) | (y))

static int prefix_match_length(const char *s1, const char *s2, int limit) {
    int len = 0;
    while (*s1++ == *s2++ && len < limit)
        ++len;
    return len;
}

static void lz77_memcpy(char *d, const char *s, int n) {
    while (n--)
        *d++ = *s++;
}

char *lz77_decode(const Lz77Token *tokens, int numTokens, int *pcbDecoded) {
    int cap = 1 << 3;
    *pcbDecoded = 0;
    char *decoded = static_cast<char *>(malloc(static_cast<size_t>(cap)));
    if (!decoded)
        return nullptr;

    for (int i = 0; i < numTokens; i++) {
        int offset = GETOFFSET(tokens[i].offset_len);
        int len = GETLENGTH(tokens[i].offset_len);
        char c = tokens[i].c;

        if (*pcbDecoded + len + 1 > cap) {
            cap <<= 1;
            char *nbuf = static_cast<char *>(realloc(decoded, static_cast<size_t>(cap)));
            if (!nbuf) {
                free(decoded);
                return nullptr;
            }
            decoded = nbuf;
        }

        if (len > 0)
            lz77_memcpy(&decoded[*pcbDecoded], &decoded[*pcbDecoded - offset], len);

        *pcbDecoded += len;
        decoded[*pcbDecoded] = c;
        *pcbDecoded += 1;
    }
    return decoded;
}

Lz77Token *lz77_encode(const char *text, int limit, int *numTokens) {
    int cap = 1 << 3;
    int nTok = 0;
    Lz77Token t{};
    char *base = const_cast<char *>(text);

    auto *encoded = static_cast<Lz77Token *>(malloc(static_cast<size_t>(cap * sizeof(Lz77Token))));
    if (!encoded)
        return nullptr;

    for (char *lookahead = base; lookahead < base + limit; lookahead++) {
        char *search = lookahead - static_cast<int>(OFFSETMASK);
        if (search < base)
            search = base;

        int max_len = 0;
        char *max_match = lookahead;

        for (; search < lookahead; search++) {
            int len = prefix_match_length(search, lookahead, LENGTHMASK);
            if (len > max_len) {
                max_len = len;
                max_match = search;
            }
        }

        if (lookahead + max_len >= base + limit)
            max_len = base + limit - lookahead - 1;

        t.offset_len = static_cast<uint8_t>(OFFSETLENGTH(lookahead - max_match, max_len));
        lookahead += max_len;
        t.c = *lookahead;

        if (nTok + 1 > cap) {
            cap <<= 1;
            auto *ne = static_cast<Lz77Token *>(
                realloc(encoded, static_cast<size_t>(cap * sizeof(Lz77Token))));
            if (!ne) {
                free(encoded);
                return nullptr;
            }
            encoded = ne;
        }
        encoded[nTok++] = t;
    }

    if (numTokens)
        *numTokens = nTok;
    return encoded;
}
