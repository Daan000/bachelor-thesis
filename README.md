# Bachelor thesis

## Open vragen

1. Is het goed om XED mee te fuzzen
    ```
    PRO: als we ook coverage guided op XED werken, dan zullen we special cases beter bestuderen.
    Inderdaad, voor special cases zal XED aparte branches hebben, die misschien
    een bug veroorzaken in de CTD.
    CONTRA: kan heel tijd-intensief zijn om dit mee te fuzzen
    ```
2. Moeten we de `CPU_context` mee muteren?
    ```
    PRO: Heel misschien is er ergens een super uitzonderlijke edge case... 
    CONTRA: Kan de fuzzing-focus weghalen van het programma.
    ```

## Requirements

- Linux (or WSL)
- GCC
- Intel XED installed in `~/.local/xed-install`
- make

The XED installation must contain `include/xed/xed-interface.h` and
`lib/libxed.so`.

## Build

Build the fuzzing harness (`main`) and the `cli` tool with:

```bash
make
```

`main` needs AFL++ in `~/AFLplusplus`. To build only the `cli` tool
(no AFL++ needed), use `make cli`.

By default, the `Makefile` uses XED from `~/.local/xed-install`. For another
installation location, pass `XED_DIR`:

```bash
make XED_DIR=/path/to/xed-install
```

Set `CTD_FIX=1` to enable the CTD fix:

```bash
make CTD_FIX=1
```

## Run

`cli` runs the CTD decoder and then disassembles the same instruction with
XED. The offset is decimal and the instruction is hexadecimal:

```bash
./cli 0 0x483c
```

The output includes the instruction bytes, the CTD result and the XED disassembly, for example:

```text
instr_data       : 483c0000000000000000000000000000
instr_data <<  0 : 483c0000000000000000000000000000

[CTD] rv = 0; ans=0x1
[XED] i = cmp al, 0x0
[XED] no memory operand; RAX=0x1
```

## Fuzz

Fuzzen kan heel gemaklijk met
```bash
make setup-fuzz # Eenmalig per boot (vraagt sudo)
make fuzz
```

Als er al resultaten in `output/` staan, dan gaat de fuzzer daarop verder.

Achter de schermen gebeurd er dan het volgende:
``` bash
make main #Compile the main-harness with afl (using the afl-gcc compiler)
mkdir -p input
printf '\220\303' > input/initial_corpus.bin # Start an initial fuzzing corpus (if it does not exist yet)
AFL_AUTORESUME=1 afl-fuzz -T "Daan & Simon" -o output -i input -G 32 -M main ./main # Then run the fuzzer, 
# De flag `-G` bepaalt het maximum aantal bytes.
```

## Clean

```bash
make clean      # Remove build products, keep fuzzing results
make clean-fuzz # Delete input/ and output/, including all saved crashes!
```
