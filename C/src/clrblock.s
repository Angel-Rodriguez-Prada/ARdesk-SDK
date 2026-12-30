;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; clrblock.s - AR_ClearBlock: un bloque, todo a 0.

        .module ar_clrblock
        .include "ar.inc"
        .globl  _ar_result, _ar_block_move
        .globl  _ar_blk, _ar_pos, _ar_buf, _ar_size, _ar_write

ZEROS           = 256

        .area   _DATA
zeros:  .ds     ZEROS                   ; (siempre a 0)
left:   .ds     2                       ; cuántas veces ZEROS

        .area   _CODE
_AR_ClearBlock::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      (_ar_blk), hl
        inc     hl
        ld      a, (hl)
        or      a, a                    ; (sin memoria: AR_NewBlock no la pidió)
        jr      NZ, 2$
        ld      a, #2                   ; AR_ERR_MEMORY
        scf
        jp      _ar_result
2$:
        ld      l, a                    ; * 64
        ld      h, #0
        add     hl, hl
        add     hl, hl
        add     hl, hl
        add     hl, hl
        add     hl, hl
        add     hl, hl
        ld      (left), hl
        ld      hl, #0
        ld      (_ar_pos), hl
        ld      (_ar_pos + 2), hl
        ld      a, #1
        ld      (_ar_write), a
1$:
        ld      hl, (left)
        ld      a, h
        or      a, l
        jp      Z, _ar_result           ; (A = 0, NC)
        dec     hl
        ld      (left), hl
        ld      hl, #zeros
        ld      (_ar_buf), hl
        ld      hl, #ZEROS
        ld      (_ar_size), hl
        call    _ar_block_move
        jr      NC, 1$
        jp      _ar_result
