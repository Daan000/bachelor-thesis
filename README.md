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

Build the program with:

```bash
make clean all
```

By default, the `Makefile` uses XED from `~/.local/xed-install`. For another
installation location, pass `XED_DIR`:

```bash
make clean all XED_DIR=/path/to/xed-install
```

Set `CTD_FIX=1` to enable the CTD fix:

```bash
make clean all CTD_FIX=1
```

## Run

`main` runs the CTD decoder and then disassembles the same instruction with
XED. The offset is decimal and the instruction is hexadecimal:

```bash
./main 0 0x483c
```

The output includes the CTD result and the XED disassembly, for example:

```text
rv = 0; ans=deadbeefcafebabe
xed = cmp al, 0x48
xed_rv = 0
```

## Fuzz

Fuzzen kan heel gemaklijk met
```bash
make fuzz
```

Achter de schermen gebeurd er dan het volgende:
``` bash
make main #Compile the main-harness with afl (using the afl-gcc compiler)
mkdir input
printf '\x90\xc3' > input/initial_corpus.bin # Start an initial fuzzing corpus
afl-fuzz -T "Daan & Simon" -o output -i input -G 16 ./main # Then run the fuzzer, 
# De flag `-G` bepaalt het maximum aantal bytes.
```

## Found Bugs

1. **String instructions**: **CTD bug**. The wrong register index is computed entirely inside `ct_decode`. The harness just fills the registers and reads addr. CTD returns r14/r15's value (0x15/0x16) where XED returns rsi/rdi's (0x7/0x8).
3. **push/call**: **CTD imprecision**, and the harness decides whether it counts. CTD deliberately returns rsp, but the write lands at rsp-8. That is only a different page when rsp is page-aligned, and then CTD touches the wrong page. That edge case is arguably a real (AEX-Notify-relevant) bug. If you make the harness compare pages instead of exact addresses, the noise disappears and only that edge case gets flagged. Note that your register fill sets rsp = 0x5, so rsp-8 always wraps to another page right now.
3. **Negative 32-bit displacements**: **CTD bug**. `imm4` is a `uint32_t`, and casting it to int64_t zero-extends it. It needs `(int64_t)(int32_t)imm4`. This is certain from the code.
4. **Page-crossing reads**: **CTD bug**, the known one that `CTD_FIX` fixes. In the unfixed path, `instr_data << shift_amount` shifts each 64-bit lane by bits, not the whole 16-byte value by bytes. Your harness only reports it because it's built without `CTD_FIX`.

## Clean

```bash
make clean
```
