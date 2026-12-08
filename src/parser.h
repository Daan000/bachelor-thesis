#ifndef PARSER_H
#define PARSER_H

#include <ctype.h>
#include <stdint.h>
#include <stddef.h>

#include "placement.h"

#define INPUT_OFFSET_BYTES 2 // because 2^(2*8) > double page size
#define INPUT_SIZE (INPUT_OFFSET_BYTES + MAX_INSTRUCTION_LEN)

typedef struct
{
    uint16_t offset; // always < VALID_OFFSET_COUNT
    uint8_t instruction_bytes[MAX_INSTRUCTION_LEN];
} input_context;

int read_input_from_buf(input_context *input, const uint8_t *buf, size_t len);

int parse_hex_bytes(const char *input, uint8_t *out_bytes, size_t max_bytes, size_t *out_len);
int parse_dec(const char *input, uint64_t *value);

#endif
