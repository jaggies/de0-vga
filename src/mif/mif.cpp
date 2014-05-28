#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/stat.h>

void printHeader(const char* inputfilename, int width, int depth)
{
	printf("-- Memory Initialization file\n");
	printf("-- Input file: %s\n", inputfilename);
	printf("DEPTH = %d;\n", depth);
	printf("WIDTH = %d;\n", width);
	printf("ADDRESS_RADIX = HEX;\n");
	printf("DATA_RADIX = HEX;\n");
}

void printContent(int wordSize, uint8_t * data, int buflen) 
{
    printf("CONTENT\n");
    printf("BEGIN\n");
    for (int i = 0; i < buflen; i+=wordSize) {
        switch(wordSize) {
            case 1: printf("%04x : %02x;\n", i, data[i]);
                break;
            case 2: printf("%04x : %04x;\n", i/wordSize, *(uint16_t*) (data+i));
                break;
            case 4: printf("%04x : %08x;\n", i/wordSize, *(uint32_t*) (data+i));
                break;
            case 8: printf("%04x : %08lx;\n", i/wordSize, *(uint64_t*) (data+i));
                break;
        }
    }
    printf("END;\n");
}

