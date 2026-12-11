#ifndef PLACEMENT_H
#define PLACEMENT_H

#include <stddef.h>

#define DOUBLE_PAGE_SIZE (2 * 4096)

Source: // https://stackoverflow.com/questions/14698350/x86-64-asm-maximum-bytes-for-an-instruction
#define MAX_INSTRUCTION_LEN 15

// Number of offsets at which MAX_INSTRUCTION_LEN bytes fit in double_page: 0..8177
#define VALID_OFFSET_COUNT (DOUBLE_PAGE_SIZE - MAX_INSTRUCTION_LEN + 1)

char *put_instruction_on_page(size_t offset, const void *instruction, size_t len);

#endif
