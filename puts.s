.global putsnum
.type putsnum, %function
.global putschar
.type putschar, %function
.global puts
.type puts, %function
.global putsf
.type putsf, %function

putsnum:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp

    add     x1, sp, #47
    strb    wzr, [x1]
    sub     x1, x1, #1

    mov     w2, #0
    cmp     x0, #0
    b.ge    .Lpos
    mov     w2, #1
    neg     x0, x0

.Lpos:
    mov     x3, #10
    cbnz    x0, .Ldigits
    mov     w4, #'0'
    strb    w4, [x1], #-1
    b       .Lsign

.Ldigits:
    cbz     x0, .Lsign
    udiv    x4, x0, x3
    msub    x5, x4, x3, x0
    add     w5, w5, #'0'
    strb    w5, [x1], #-1
    mov     x0, x4
    b       .Ldigits

.Lsign:
    cbz     w2, .Lwrite
    mov     w4, #'-'
    strb    w4, [x1], #-1

.Lwrite:
    add     x1, x1, #1
    add     x4, sp, #47
    sub     x2, x4, x1

    mov     x0, #1
    mov     x8, #64
    svc     #0

    ldp     x29, x30, [sp], #48
    ret


putschar:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp

    strb    w0, [sp, #8]
    add     x1, sp, #8
    mov     x2, #1
    mov     x0, #1
    mov     x8, #64
    svc     #0

    ldp     x29, x30, [sp], #16
    ret


puts:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp

    mov     x1, x0
    mov     x2, #0

.Lstrlen_loop:
    ldrb    w3, [x1, x2]
    cbz     w3, .Lstrlen_done
    add     x2, x2, #1
    b       .Lstrlen_loop

.Lstrlen_done:
    cbz     x2, .Lputs_done
    mov     x0, #1
    mov     x8, #64
    svc     #0

.Lputs_done:
    ldp     x29, x30, [sp], #16
    ret


putsf:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp

    fcvt    d0, s0
    str     d0, [sp, #16]

    fmov    x9, d0
    lsr     x10, x9, #63
    str     x10, [sp, #24]

    fabs    d10, d0
    fcvtzs  x11, d10

    scvtf   d11, x11
    fsub    d12, d10, d11

    mov     x12, #100
    scvtf   d13, x12
    fmul    d12, d12, d13
    fmov    d14, #0.5
    fadd    d12, d12, d14
    fcvtzs  x13, d12

    cmp     x13, #100
    b.lt    .Lfrac_ok
    mov     x13, #0
    add     x11, x11, #1

.Lfrac_ok:
    // Tulis ke buffer lokal di [sp+32 .. sp+47]
    add     x1, sp, #47
    strb    wzr, [x1]
    sub     x1, x1, #1

    // Bagian desimal (2 digit: x13)
    mov     x3, #10
    udiv    x4, x13, x3
    msub    x5, x4, x3, x13
    add     w5, w5, #'0'
    strb    w5, [x1], #-1

    add     w4, w4, #'0'
    strb    w4, [x1], #-1

    // Titik desimal '.'
    mov     w4, #'.'
    strb    w4, [x1], #-1

    // Bagian bulat (x11)
    mov     x0, x11
    cbnz    x0, .Lint_loop
    mov     w4, #'0'
    strb    w4, [x1], #-1
    b       .Lcheck_sign

.Lint_loop:
    cbz     x0, .Lcheck_sign
    udiv    x4, x0, x3
    msub    x5, x4, x3, x0
    add     w5, w5, #'0'
    strb    w5, [x1], #-1
    mov     x0, x4
    b       .Lint_loop

.Lcheck_sign:
    ldr     x10, [sp, #24]
    cbz     x10, .Lwrite_buf
    cmp     x11, #0
    b.ne    .Lput_minus
    cmp     x13, #0
    b.eq    .Lwrite_buf

.Lput_minus:
    mov     w4, #'-'
    strb    w4, [x1], #-1

.Lwrite_buf:
    add     x1, x1, #1
    add     x4, sp, #47
    sub     x2, x4, x1

    mov     x0, #1
    mov     x8, #64
    svc     #0

    ldr     d0, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

