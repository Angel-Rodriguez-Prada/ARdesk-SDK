;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fopen.s - AR_OpenFile, AR_CreateFile: el fichero, o 255 (AR_error).

        .module ar_fopen
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_OpenFile::
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        SIS     SIS_F_ABRE
        jr      opened
_AR_CreateFile::
        pop     bc
        pop     de
        push    de
        push    bc
        SIS     SIS_F_CREA
opened:
        push    af
        push    bc
        call    _ar_result
        pop     bc
        pop     af
        ld      l, b
        ret     NC
        ld      l, #0xFF
        ret
