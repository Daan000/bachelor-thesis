# Compile

Encode an instruction to machine code with XED.
`xed_compiler.c` currently encodes `add rbx, qword ptr [rcx+rdx*4+0x10]`
to `48 03 5c 91 10` (hex: `0x48035c9110`).
Edit the encoder request in `xed_compiler.c` to encode a different instruction.

Build and run from the repository root:
```bash
make xed_compiler
./xed_compiler
```

which prints
```
Encoded bytes (5): 48 03 5c 91 10
Encoded bytes hex (5): 0x48035c9110
```

The resulting hex can be tested with the CLI:
```bash
make cli
./cli 0 0x48035c9110
```

which returns
```
instr_data       : 48035c91100000000000000000000000
instr_data <<  0 : 48035c91100000000000000000000000

[CTD] rv = 1; ans=0x1e
[XED] i = add rbx, qword ptr [rcx+rdx*4+0x10]
[XED] xed_memop0 = 0x1e
```
