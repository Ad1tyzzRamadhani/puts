.global putsnum
.type putsnum, %function                              
.global putschar                                      
.type putschar, %function

.global puts
.type puts, %function

.global putsf
.type putsf, %function

// ==========================================
// 1. putsnum(int64_t n)
// Mencetak angka bulat bertanda (integer)
// ==========================================
putsnum:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp

    add     x1, sp, #47
    strb    wzr, [x1]
    sub     x1, x1, #1          // x1 = pointer cursor tulis

    mov     w2, #0              // w2 = flag negatif
    cmp     x0, #0
    b.ge    .Lpos
    mov     w2, #1
    neg     x0, x0              // x0 = |n|

.Lpos:
    mov     x3, #10
    cbnz    x0, .Ldigits
    mov     w4, #'0'
    strb    w4, [x1], #-1
    b       .Lsign

.Ldigits:
    cbz     x0, .Lsign
    udiv    x4, x0, x3          // x4 = x0 / 10
    msub    x5, x4, x3, x0      // x5 = sisa bagi (0..9)
    add     w5, w5, #'0'
    strb    w5, [x1], #-1
    mov     x0, x4
    b       .Ldigits

.Lsign:
    cbz     w2, .Lwrite
    mov     w4, #'-'
    strb    w4, [x1], #-1

.Lwrite:
    add     x1, x1, #1          // x1 = pointer ke karakter pertama string
    add     x4, sp, #47         // x4 = akhir buffer (null terminator)
    sub     x2, x4, x1          // x2 = panjang byte

    mov     x0, #1              // fd = 1 (stdout)
    mov     x8, #64             // syscall write
    svc     #0

    ldp     x29, x30, [sp], #48
    ret


// ==========================================
// 2. putschar(char c)
// Mencetak satu karakter tunggal ke stdout
// Karakter diterima lewat register w0 / x0
// ==========================================
putschar:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp

    strb    w0, [sp, #8]        // Simpan karakter di stack
    add     x1, sp, #8          // x1 = pointer ke karakter
    mov     x2, #1              // panjang = 1 byte
    mov     x0, #1              // fd = 1 (stdout)
    mov     x8, #64             // syscall write
    svc     #0

    ldp     x29, x30, [sp], #16
    ret


// ==========================================
// 3. puts(const char* str)
// Mencetak string null-terminated (char*)
// Alamat string diterima lewat x0
// ==========================================
puts:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp

    mov     x1, x0              // x1 = pointer string awal
    mov     x2, #0              // x2 = hitungan panjang string (length)

.Lstrlen_loop:
    ldrb    w3, [x1, x2]
    cbz     w3, .Lstrlen_done
    add     x2, x2, #1
    b       .Lstrlen_loop

.Lstrlen_done:
    cbz     x2, .Lputs_done     // Jika kosong, langsung selesai
    mov     x0, #1              // fd = 1 (stdout)
    mov     x8, #64             // syscall write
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
    cbz     x10, .Lprint_int
    cmp     x11, #0
    b.ne    .Lemit_minus
    cmp     x13, #0
    b.eq    .Lprint_int

.Lemit_minus:
    mov     w0, #'-'
    bl      putschar

.Lprint_int:
    mov     x0, x11
    str     x13, [sp, #24]
    bl      putsnum

    mov     w0, #'.'
    bl      putschar

    ldr     x13, [sp, #24]

    cmp     x13, #10
    b.ge    .Lprint_frac
    mov     w0, #'0'
    bl      putschar

.Lprint_frac:
    mov     x0, x13
    bl      putsnum

    ldr     d0, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

