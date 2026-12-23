\# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations



\## A. Project Overview

This project implements `src/register\_analyzer.asm` in NASM x86-64 for SASM. It demonstrates general-purpose and special-purpose registers, subregister relationships, memory addressing modes, `RFLAGS` behavior under arithmetic operations, and 8-bit bitwise operations stored back into memory.



\## B. Register Organization

\- \*\*General-purpose registers:\*\* `RAX`, `RBX`, `RCX`, `RDX` (plus subregisters `EAX`/`AX`/`AH`/`AL`, etc.) are used for arithmetic, data movement, loop/index counters, and I/O.

\- \*\*Subregister behavior:\*\* Writing to `AL` modifies bits `0..7`; writing to `AX` modifies bits `0..15`; writing to `EAX` in x86-64 zero-extends the result and clears bits `32..63` of `RAX`.

\- \*\*Special-purpose registers:\*\*

&#x20; - `RIP`: instruction pointer (address of the next instruction; advances sequentially or via jumps/calls).

&#x20; - `RFLAGS`: status, control, and system flags (`ZF`, `CF`, `SF`, `OF`).

&#x20; - `RSP`: stack pointer (top of stack).

&#x20; - `RBP`: base/frame pointer.

\- \*\*Segment registers (conceptual in x86-64):\*\* `CS` (code), `DS` (data), `SS` (stack), `ES` (extra). Not modified manually in user-mode x86-64 code.



!\[Registers](docs/screenshots/registers.png)



\## C. Addressing Modes

\- \*\*Register (`mov rax, rbx`):\*\* source and destination are both registers.

\- \*\*Immediate (`mov rcx, 100`, `mov rdx, 0x1234`):\*\* constant operand encoded in the instruction.

\- \*\*Direct (`\[numbers]`):\*\* fixed memory address from symbol.

\- \*\*Register indirect (`lea rbx, \[numbers]` + `\[rbx]`):\*\* address loaded into `RBX`, dereferenced via `\[rbx]`.

\- \*\*Based-indexed \& displacement (`\[rbx + rcx\*8]`, `\[numbers + 8]`, `\[numbers + rcx\*8 + 0]`):\*\* effective address = `Base + Index \* Scale + Displacement`. Since each `dq` element is 8 bytes, `Scale = 8`.



!\[Memory](docs/screenshots/memory.png)



\## D. Processor Flags

| Operation | Result | ZF | CF | SF | OF |

| --- | --- | --- | --- | --- | --- |

| 25 - 25 | 0 | 1 | 0 | 0 | 0 |

| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |

| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |



\- `ZF` is set when the arithmetic result is `0`.

\- `CF` indicates unsigned carry or borrow (`3 - 5` underflows unsigned 16-bit arithmetic).

\- `SF` copies the most significant (sign) bit of the result.

\- `OF` indicates signed overflow (`127 + 1` exceeds signed 8-bit max `+127`, wrapping to `-128` / `0x80`).



!\[Flags](docs/screenshots/flags.png)



\## E. Bitwise Operations

| Operation | Operand A (hex / bin) | Operand B (hex / bin) | Result (hex / bin) |

| --- | --- | --- | --- |

| AND | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x0C` (`00001100`) |

| OR | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x3F` (`00111111`) |

| XOR | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x33` (`00110011`) |

| NOT | `0x3C` (`00111100`) | — | `0xC3` (`11000011`) |



`NOT` inverts every bit and does not modify `RFLAGS`.



!\[Bitwise](docs/screenshots/bitwise.png)



\## F. Instructions to Compile and Run

1\. Install SASM configured for x86-64 NASM.

2\. Open `src/register\_analyzer.asm`.

3\. Place breakpoints at the marked lines (`\[BP 1]`..`\[BP 9]`).

4\. Build and run in Debug mode (`F9` / `F8`) to inspect registers, memory variables, and `RFLAGS`.



\## G. Reflection

Working with `register\_analyzer.asm` in SASM made the hardware rules of x86-64 concrete: subregister writes behave differently at 8/16-bit vs 32-bit boundaries (zero-extension of `RAX`), and effective address calculation requires multiplying indices by element size (`8` bytes for `dq`).



Inspecting `RFLAGS` right after `sub` and `add` clarified why `CF` and `OF` are separate concepts—unsigned borrow/carry versus signed wrap-around—while `AND`, `OR`, `XOR`, and `NOT` showed how bit masks isolate, combine, toggle, or invert flags and hardware fields.

