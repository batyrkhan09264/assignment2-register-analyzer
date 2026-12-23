%include "io64.inc"

section .data
    ; Part A: General-Purpose Registers
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; Part B: Memory Addressing
    numbers     dq 10, 20, 30, 40, 50
    mem_first   dq 0
    mem_based   dq 0
    mem_elem1   dq 0
    mem_elem2   dq 0
    mem_elem4   dq 0

    ; Section 4: Bitwise Operations
    bit_a       db 0x3C
    bit_b       db 0x0F
    res_and     db 0
    res_or      db 0
    res_xor     db 0
    res_not     db 0

section .text
global main
main:
    push rbp
    mov rbp, rsp

    ; =========================================================
    ; 1) Register Operations and Organization
    ; =========================================================
    ; Task 1: Register Assignment
    mov rax, [value_a]          ; RAX = 100
    mov rbx, [value_b]          ; RBX = 250
    mov rcx, [value_c]          ; RCX = 500
    mov rdx, 0
    mov dl,  [byte_data]        ; DL  = 0x3A (byte_data)
    mov dx,  [word_data]        ; DX  = 0x1234 (word_data)
    mov al,  [byte_data]        ; AL  = 0x3A

    ; Task 2: Register Relationships Experiment
    mov rax, 0x123456789ABCDEF0 ; [BP 1] RAX = 0x123456789ABCDEF0
    mov al,  0x55               ; [BP 2] AL  = 0x55 (upper bits preserved)
    mov ax,  0x1122             ; [BP 3] AX  = 0x1122 (upper 48 bits preserved)
    mov eax, 0xAABBCCDD         ; [BP 4] EAX = 0xAABBCCDD (upper 32 bits of RAX zeroed)
    PRINT_HEX 8, rax
NEWLINE

    ; =========================================================
    ; 2) Addressing Modes
    ; =========================================================
    ; Part A: Register and Immediate
    mov rax, rbx                ; register addressing: RAX <- RBX
    mov rcx, 100                ; immediate addressing: RCX <- 100
    mov rdx, 0x1234             ; immediate addressing: RDX <- 0x1234

    ; Part B.1: Direct Memory Addressing
    mov rax, [numbers]          ; RAX = numbers[0] (10)

    ; Part B.2: Register Indirect Addressing
    lea rbx, [numbers]          ; RBX = &numbers[0]
    mov rax, [rbx]              ; RAX = *RBX (10)
    mov [mem_first], rax        ; save to memory

    ; Part B.3: Based-Indexed Addressing
    lea rbx, [numbers]          ; base = &numbers[0]
    mov rcx, 2                  ; index = 2
    mov rax, [rbx + rcx*8]      ; RAX = numbers[2] (30)
    mov [mem_based], rax        ; save to memory

    ; Part B.4: Displacement and Indexed Addressing
    mov rax, [numbers + 8]      ; numbers[1] = 20
    mov [mem_elem1], rax

    mov rcx, 2
    mov rax, [numbers + rcx*8]  ; numbers[2] = 30
    mov [mem_elem2], rax

    mov rcx, 4
    mov rax, [numbers + rcx*8 + 0] ; numbers[4] = 50
    mov [mem_elem4], rax        ; [BP 5] inspect mem_first..mem_elem4
    PRINT_UDEC 8, [mem_first]
    NEWLINE
PRINT_UDEC 8, [mem_based]
NEWLINE
PRINT_UDEC 8, [mem_elem1]
NEWLINE
PRINT_UDEC 8, [mem_elem2]
NEWLINE
PRINT_UDEC 8, [mem_elem4]
NEWLINE

    ; =========================================================
    ; 3) Processor Flags
    ; =========================================================
    ; Part A: ZF = 1
    mov rax, 25
    sub rax, 25    
    PUSHFQ
pop rax
PRINT_HEX 8, rax
NEWLINE             ; [BP 6] result=0, ZF=1, CF=0, SF=0, OF=0

    ; Part B & C: CF = 1, SF = 1 (16-bit borrow)
    mov ax, 3
    sub ax, 5        
    PUSHFQ
pop rax
PRINT_HEX 8, rax
NEWLINE           ; [BP 7] AX=0xFFFE, ZF=0, CF=1, SF=1, OF=0

    ; Part D: OF = 1, SF = 1 (8-bit signed overflow)
    mov al, 127
    add al, 1             
    PUSHFQ
pop rax
PRINT_HEX 8, rax
NEWLINE      ; [BP 8] AL=0x80, ZF=0, CF=0, SF=1, OF=1

    ; =========================================================
    ; 4) Bitwise Operations
    ; =========================================================
    ; Part A: AND (0x3C & 0x0F = 0x0C)
    mov al, [bit_a]
    and al, [bit_b]
    mov [res_and], al

    ; Part B: OR (0x3C | 0x0F = 0x3F)
    mov al, [bit_a]
    or  al, [bit_b]
    mov [res_or], al

    ; Part C: XOR (0x3C ^ 0x0F = 0x33)
    mov al, [bit_a]
    xor al, [bit_b]
    mov [res_xor], al

    ; Part D: NOT (~0x3C = 0xC3, flags unchanged)
    mov al, [bit_a]
    not al
    mov [res_not], al    
    PRINT_HEX 1, [res_and]
    NEWLINE
PRINT_HEX 1, [res_or]
NEWLINE
PRINT_HEX 1, [res_xor]
NEWLINE
PRINT_HEX 1, [res_not]
NEWLINE       ; [BP 9] inspect res_and..res_not

    xor rax, rax
    pop rbp
    ret