CFLAGS = -O2
CTD_CFLAGS = -mavx2 -masm=intel -DCTD_UNIT_TEST
AFL_CC = $(HOME)/AFLplusplus/afl-gcc-fast
# AFL_USE_ASAN=0 # see readme Marco

XED_DIR = $(HOME)/.local/xed-install
XED_CFLAGS += -I$(XED_DIR)/include
XED_LDFLAGS = -L$(XED_DIR)/lib -Wl,-rpath,$(XED_DIR)/lib
XED_LIBS = -lxed

ifeq ($(CTD_FIX),1)
    CTD_CFLAGS += -DCTD_FIX
endif

COMMON_SRC = src/ctd/ctd.c src/xed.c src/parser.c src/placement.c src/register_fill.c src/ctd/asm.S
COMMON_HEADERS = src/ctd/ctd.h src/xed.h src/parser.h src/placement.h src/register_fill.h

ALL_CFLAGS = $(CTD_CFLAGS) $(CFLAGS) $(XED_CFLAGS)
BUILD_FLAGS = $(ALL_CFLAGS) $(XED_LDFLAGS) $(XED_LIBS) $(AFL_CC)

all: main cli

xed_compiler: scripts/xed_compiler/xed_compiler.c build/flags
	gcc -O2 $(XED_CFLAGS) $< -o $@ $(XED_LDFLAGS) $(XED_LIBS)

cli: src/cli.c $(COMMON_SRC) $(COMMON_HEADERS) build/flags
	gcc $(ALL_CFLAGS) src/cli.c $(COMMON_SRC) -o $@ $(XED_LDFLAGS) $(XED_LIBS)

test-regression: cli
	python3 -m unittest discover -s tests/regression -p "test_*.py" -v

main: src/main.c $(COMMON_SRC) $(COMMON_HEADERS) build/flags
	$(AFL_CC) $(ALL_CFLAGS) src/main.c $(COMMON_SRC) -o $@ $(XED_LDFLAGS) $(XED_LIBS)

# A fuzz input is 2 offset bytes + 15 instruction bytes (see src/parser.h)
fuzz: main input/initial_corpus.bin
	AFL_AUTORESUME=1 afl-fuzz -T "Daan & Simon" -o output -i input -G 17 -M main ./main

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

# Seed: offset 0 (bytes `00 00`), followed by `nop; ret`.
# Octal escapes: `\x90` is not supported by every /bin/sh (e.g. dash).
input/initial_corpus.bin:
	mkdir -p input
	printf '\000\000\220\303' > $@

# Only rewritten when a build flag (e.g. CTD_FIX) changes, which triggers a rebuild.
build/flags: FORCE
	@mkdir -p build
	@echo '$(BUILD_FLAGS)' | cmp -s - $@ || echo '$(BUILD_FLAGS)' > $@

FORCE:

.PHONY: all fuzz generate_register_fill clean clean-fuzz setup-fuzz FORCE
