#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/stat.h>
#include "mif.h"


int main(int argc, char **argv)
{
    static const int wordSize = 2;
    struct stat st;
    if ((argc > 1) && (stat(argv[1], &st) != -1)) {
        FILE *fp = fopen(argv[1], "rb");
        printHeader(argv[1], 8 * wordSize, st.st_size / wordSize);
        unsigned char buff[st.st_size];
        if (st.st_size != fread(buff, 1, st.st_size, fp)) {
            fprintf(stderr, "Short read\n");
            exit(-1);
        }
        printContent(wordSize, buff, st.st_size);
    } else {
        fprintf(stderr, "Usage: %s <input> <output>\n", argv[0]);
    }
}
