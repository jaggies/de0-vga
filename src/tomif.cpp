#include <stdio.h>
#include <stdlib.h>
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

int main(int argc, char **argv)
{
	struct stat st;
	if ((argc > 1) && (stat(argv[1], &st) != -1)) {
		FILE *fp = fopen(argv[1], "rb");
		printHeader(argv[1], 8, st.st_size);
		unsigned char buff[st.st_size+1];
		if (st.st_size != fread(buff, 1, st.st_size, fp)) {
			fprintf(stderr, "Short read\n");
			exit(-1);
		}
		printf("CONTENT\n");
		printf("BEGIN\n");
		for (int i = 0; i < st.st_size; i++) {
			printf("%04x : %02x;\n", i, buff[i]);
		}
		printf("END;\n");
	} else {
		fprintf(stderr, "Usage: %s <input> <output>\n", argv[0]);
	}
}
