;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; textw.s - AR_TextWidth: lo que mide un texto, en puntos.

        .module ar_textw
        .include "ar.inc"

        .area   _CODE
_AR_TextWidth::
        pop     bc
        pop     hl
        push    hl
        push    bc
        SIS     SIS_T_ANCHO
        ld      l, c
        ld      h, b
        ret
