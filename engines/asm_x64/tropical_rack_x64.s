/* SPDX-License-Identifier: Apache-2.0 */
/* Copyright (c) 2026 Alexander Stephen Donahue.
 *
 * Hand-written GNU x86-64 Assembly (Windows x64 / Microsoft ABI) differential kernels:
 *   1. tropical_fw_step_x64(int64_t *D, int64_t n, int64_t p)
 *      Exact max-plus Floyd-Warshall relaxation pass:
 *        D[i*n + j] = max(D[i*n + j], D[i*n + p] + D[p*n + j])
 *      using branchless signed cmovg.
 *   2. rack_kink_invariance_x64(const uint8_t *op, int64_t n)
 *      Returns 1 iff for all x, z in 0..n-1, op[op[x*n+x]*n + z] == op[x*n + z].
 */
    .intel_syntax noprefix
    .text

    .globl tropical_fw_step_x64
tropical_fw_step_x64:
    /* Microsoft x64 ABI:
       rcx = int64_t *D
       rdx = int64_t n
       r8  = int64_t p
    */
    push rbx
    push rsi
    push rdi
    push r12
    push r13
    push r14

    test rdx, rdx
    jle .Lfw_done

    /* r12 = p * n (element offset of row p) */
    mov r12, r8
    imul r12, rdx
    /* r13 = &D[p*n] */
    lea r13, [rcx + r12*8]

    xor r9, r9                  /* i = 0 */
    xor r14, r14                /* i * n = 0 */
.Lfw_outer:
    cmp r9, rdx
    jge .Lfw_done

    /* r10 = D[i*n + p] */
    mov rax, r14
    add rax, r8
    mov r10, QWORD PTR [rcx + rax*8]

    /* rsi = &D[i*n] */
    lea rsi, [rcx + r14*8]

    xor r11, r11                /* j = 0 */
.Lfw_inner:
    cmp r11, rdx
    jge .Lfw_next_i

    /* rbx = D[i*n + p] + D[p*n + j] */
    mov rbx, r10
    add rbx, QWORD PTR [r13 + r11*8]

    /* rdi = D[i*n + j] */
    mov rdi, QWORD PTR [rsi + r11*8]

    /* branchless max(rdi, rbx) */
    cmp rbx, rdi
    cmovg rdi, rbx
    mov QWORD PTR [rsi + r11*8], rdi

    inc r11
    jmp .Lfw_inner

.Lfw_next_i:
    inc r9
    add r14, rdx
    jmp .Lfw_outer

.Lfw_done:
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret


    .globl rack_kink_invariance_x64
rack_kink_invariance_x64:
    /* Microsoft x64 ABI:
       rcx = const uint8_t *op
       rdx = int64_t n
       returns rax = 1 if L_{kink(x)}(z) == L_x(z) for all x,z else 0
    */
    push rbx
    push r12
    push r13

    mov rax, 1
    test rdx, rdx
    jle .Lrk_done

    xor r8, r8                  /* x = 0 */
    xor r9, r9                  /* x * n = 0 */
.Lrk_outer:
    cmp r8, rdx
    jge .Lrk_ok

    /* kx = op[x*n + x] */
    mov r10, r9
    add r10, r8
    movzx r11, BYTE PTR [rcx + r10]

    /* r12 = kx * n */
    mov r12, r11
    imul r12, rdx

    xor r13, r13                /* z = 0 */
.Lrk_inner:
    cmp r13, rdx
    jge .Lrk_next_x

    mov rbx, r9
    add rbx, r13
    movzx eax, BYTE PTR [rcx + rbx]

    mov rbx, r12
    add rbx, r13
    movzx r10d, BYTE PTR [rcx + rbx]

    cmp eax, r10d
    jne .Lrk_fail

    inc r13
    jmp .Lrk_inner

.Lrk_next_x:
    inc r8
    add r9, rdx
    jmp .Lrk_outer

.Lrk_ok:
    mov rax, 1
    jmp .Lrk_done

.Lrk_fail:
    xor rax, rax

.Lrk_done:
    pop r13
    pop r12
    pop rbx
    ret
