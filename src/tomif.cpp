#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/stat.h>

const int wordSize = 2; // number of bytes

void printHeader(const char* inputfilename, int width, int depth)
{
	printf("-- Memory Initialization file\n");
	printf("-- Input file: %s\n", inputfilename);
	printf("DEPTH = %d;\n", depth);
	printf("WIDTH = %d;\n", width);
	printf("ADDRESS_RADIX = HEX;\n");
	printf("DATA_RADIX = HEX;\n");
}

int main(int argc, char **argv)
{
	struct stat st;
	if ((argc > 1) && (stat(argv[1], &st) != -1)) {
		FILE *fp = fopen(argv[1], "rb");
		printHeader(argv[1], 8 * wordSize, st.st_size / wordSize);
		unsigned char buff[st.st_size];
		if (st.st_size != fread(buff, 1, st.st_size, fp)) {
			fprintf(stderr, "Short read\n");
			exit(-1);
		}
		printf("CONTENT\n");
		printf("BEGIN\n");
		for (int i = 0; i < st.st_size; i+=wordSize) {
			switch(wordSize) {
				case 1: printf("%04x : %02x;\n", i, buff[i]);
					break;
				case 2: printf("%04x : %04x;\n", i/wordSize, *(uint16_t*) (buff+i));
					break;
				case 4: printf("%04x : %08x;\n", i/wordSize, *(uint32_t*) (buff+i));
					break;
				case 8: printf("%04x : %08lx;\n", i/wordSize, *(uint64_t*) (buff+i));
					break;
			}
		}
		printf("END;\n");
	} else {
		fprintf(stderr, "Usage: %s <input> <output>\n", argv[0]);
	}
}
