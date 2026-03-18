#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv)
{
	if (argc < 2) {
		fprintf(stderr, "Usage: %s file\n", argv[0]);
		exit(0);
	}
	FILE *fp = fopen(argv[1], "r");
	if (!fp) {
		fprintf(stderr, "Can't open input %s\n", argv[1]);
		exit(0);
	}
	char* buff = (char*) malloc(512*512);
	int size = 0;
	int n = 0;
	unsigned int addr, data;
	char* ptr = buff;
	do {
		fscanf(fp, "%x : %x;\n", &addr, &data);
		fprintf(stderr, "Read %X %X\n", addr, (char) data);
		*ptr++ = data;
		size++;
	} while (!feof(fp));
	FILE *fpout = fopen("out.dat", "w");
	fwrite(buff, 1, size, fpout);
	fclose(fp);
	fclose(fpout);
}
