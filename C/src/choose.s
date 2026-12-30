;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; choose.s - AR_ChooseFile: el selector de ficheros. Los parámetros están en
;; la pila en el mismo orden que en su tabla (DF_*, src/sis.inc).

        .module ar_choose
        .include "ar.inc"
        .globl  _ar_result, _ar_top_again

DF_TIPOS        = 0x40

        .area   _DATA
table:  .ds     9                       ; modo, título, ruta, nombre, tipos

        .area   _CODE
_AR_ChooseFile::
        ld      hl, #2
        add     hl, sp
        ld      de, #table
        ld      bc, #9
        ldir
        ld      hl, (table + 7)
        ld      a, h
        or      a, l
        ld      hl, #table
        jr      Z, 1$
        ld      a, (hl)
        or      a, #DF_TIPOS
        ld      (hl), a
1$:
        SIS     SIS_D_FICHERO
        call    _ar_top_again
        push    af
        call    _ar_result
        pop     af
        ld      l, #0
        ret     C
        or      a, a
        ret     NZ                      ; (cancelado)
        inc     l
        ret
