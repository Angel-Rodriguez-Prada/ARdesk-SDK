;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; draw.s - AR_Draw: una lista de órdenes (DO_*, src/sis.inc).

        .module ar_draw
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_Draw::
        pop     bc
        pop     hl
        push    hl
        push    bc
_ar_draw::                              ; HL = la lista
        CTL     CTL_DIBUJA
        jp      _ar_result
