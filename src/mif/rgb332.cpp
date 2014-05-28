#include <stdio.h>
#include <stdint.h>
#include "mif.h"

int main(int argc, char **argv)
{
    uint32_t buff[256];
    int wordSize = 4;
    for (int i = 0; i < 256; i++) {
        unsigned char rbits = (i >> 5) & 0x7;
	unsigned char gbits = (i >> 2) & 0x7 ;
	unsigned char bbits = i & 0x3;
	int32_t red = rbits*255/7;
	int32_t grn = gbits*255/7;
	int32_t blu = bbits*255/3;
	//printf("%02x: %02x %02x %02x\n", i, red, grn, blu);
	buff[i] = (red << 16) | (grn << 8) | blu;
    }
    printHeader(argv[1], 8 * wordSize, sizeof(buff) / sizeof(buff[0]));
    printContent(wordSize, (uint8_t*) buff, sizeof(buff));
}
