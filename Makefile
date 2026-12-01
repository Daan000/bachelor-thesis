CFLAGS = -mavx2 -O2 -masm=intel -g -DCTD_UNIT_TEST
AFL_CC = $(HOME)/AFLplusplus/afl-gcc-fast
# AFL_USE_ASAN=0 # see readme Marco

XED_DIR = $(HOME)/.local/xed-install
XED_CFLAGS = -I$(XED_DIR)/include
XED_LDFLAGS = -L$(XED_DIR)/lib -Wl,-rpath,$(XED_DIR)/lib
XED_LIBS = -lxed


ifeq ($(CTD_FIX),1)
    CFLAGS += -DCTD_FIX
endif

all: main cli

xed-compile:
	g++ -O2 scripts/xed_compiler/xed_compiler.cpp $(XED_CFLAGS) $(XED_LDFLAGS) -lxed -o xed_compiler
	./xed_compiler

cli: src/cli.c src/xed.c src/xed.h src/ctd/ctd.c src/parser.c src/placement.c src/ctd/asm.S src/register_fill.c
	gcc $(CFLAGS) $(XED_CFLAGS) src/ctd/ctd.c src/cli.c src/xed.c src/parser.c src/placement.c src/ctd/asm.S src/register_fill.c -o cli $(XED_LDFLAGS) $(XED_LIBS)

fuzz: main
	afl-fuzz -T "Daan & Simon" -o output -i input -G 32 -M main ./main

main: src/main.c src/xed.c src/xed.h src/ctd/ctd.c src/parser.c src/placement.c src/ctd/asm.S src/register_fill.c
	$(AFL_CC) $(CFLAGS) $(XED_CFLAGS) src/ctd/ctd.c src/main.c src/xed.c src/parser.c src/placement.c src/ctd/asm.S src/register_fill.c -o $@ $(XED_LDFLAGS) $(XED_LIBS)

generate_register_fill:
	python3 scripts/register_fill/main.py

# Remove build products only. Fuzzing results are kept, see `clean-fuzz`.
clean:
	rm -f main cli xed_compiler
	rm -rf build

# Deletes the corpus and ALL fuzzing results, including saved crashes.
clean-fuzz:
	rm -rf input output

# Needed once per boot, so that AFL++ can see crashes. Asks for sudo.
setup-fuzz:
	echo core | sudo tee /proc/sys/kernel/core_pattern

# Continue an earlier run in output/ if there is one.
fuzz: export AFL_AUTORESUME = 1
fuzz: input/initial_corpus.bin

# Octal escapes: `\x90` is not supported by every /bin/sh (e.g. dash).
input/initial_corpus.bin:
	mkdir -p input
	printf '\220\303' > $@

# Rebuild when a header or a build flag (e.g. CTD_FIX) changes.
HEADERS = src/ctd/ctd.h src/parser.h src/placement.h src/register_fill.h src/xed.h
BUILD_FLAGS = $(CFLAGS) $(XED_CFLAGS) $(XED_LDFLAGS) $(XED_LIBS) $(AFL_CC)

main cli: $(HEADERS) build/flags

build/flags: FORCE
	@mkdir -p build
	@echo '$(BUILD_FLAGS)' | cmp -s - $@ || echo '$(BUILD_FLAGS)' > $@

FORCE:

.PHONY: all xed-compile fuzz generate_register_fill clean clean-fuzz setup-fuzz FORCE
