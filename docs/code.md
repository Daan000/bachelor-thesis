# Overview:

![overview image](images/overview.png)

## Code:

Data structures:
![structure image](images/structure.png)

- **rip**: Register Instruction Pointer. Pointer to the instruction which is to be executed.
- **rax**: Register Accumulator Extended.
- **r8**: General Purpose Register. Contains extra context

Een fuzz-input bestaat uit 17 bytes (ontbrekende bytes tellen als 0):

| Bytes | Betekenis                                                                   |
| ----- | --------------------------------------------------------------------------- |
| 0-1   | offset, little-endian, modulo 8178 (zodat 15 bytes passen in de 2 pagina's) |
| 2-16  | de instructiebytes                                                          |

Elke waarde van de offsetbytes geeft dus een geldige plaats.

## Return value

### rv

- 0: no access
- 1: read
- 2: write

### ans

absolute adress

# Useful links

## xed

- https://github.com/intelxed/xed/blob/main/examples/xed-dec-agen.c
- https://intelxed.github.io/ref-manual/group__AGEN.html
