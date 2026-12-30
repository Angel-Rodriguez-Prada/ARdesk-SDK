;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fseek.s - AR_SeekFile: la posición nueva, en DE:HL (-1 con un error).

        .module ar_fseek
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_SeekFile::
        ld      hl, #2
        add     hl, sp
        ld      b, (hl)                 ; el fichero
        inc     hl
        ld      c, (hl)                 ; el desplazamiento, de 32 bits
        inc     hl
        ld      a, (hl)
        inc     hl
        push    af
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)                 ; desde dónde
        pop     hl
        ld      l, c
        SIS     SIS_F_POSICION
        push    hl
        push    af
        call    _ar_result
        pop     af
        pop     hl
        ret     NC
        ld      hl, #0xFFFF
        ld      d, h
        ld      e, l
        ret
