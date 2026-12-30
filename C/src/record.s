;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; record.s - AR_ReadRecord, AR_WriteRecord: la ficha n de un bloque, todas
;; del mismo tamaño: (bloque, n, ficha, tamaño).

        .module ar_record
        .include "ar.inc"
        .globl  _ar_result, _ar_block_move
        .globl  _ar_blk, _ar_pos, _ar_buf, _ar_size, _ar_write

        .area   _CODE
_AR_ReadRecord::
        xor     a, a
        jr      record
_AR_WriteRecord::
        ld      a, #1
record:
        ld      (_ar_write), a
        ld      hl, #2
        add     hl, sp
        ld      de, #_ar_blk
        ld      bc, #2
        ldir
        ld      c, (hl)                 ; BC = n
        inc     hl
        ld      b, (hl)
        inc     hl
        push    bc
        ld      de, #_ar_buf            ; la ficha y su tamaño
        ld      bc, #4
        ldir
        pop     bc
        ;; DE:HL = BC * el tamaño
        ld      de, (_ar_size)
        ld      hl, #0
        ld      a, #16
1$:
        add     hl, hl
        rl      e
        rl      d
        jr      NC, 2$
        add     hl, bc
        jr      NC, 2$
        inc     de
2$:
        dec     a
        jr      NZ, 1$
        ld      (_ar_pos), hl
        ld      (_ar_pos + 2), de
        call    _ar_block_move
        jp      _ar_result
