;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; draw.s - AR_Draw: una lista de órdenes (DO_*, src/sis.inc).

        .module ar_draw
        .include "ar.inc"
        .globl  _ar_result, _ar_can_draw

        .area   _CODE
_AR_Draw::
        pop     bc
        pop     hl
        push    hl
        push    bc
_ar_draw::                              ; HL = la lista
        call    _ar_can_draw
        jr      NZ, 1$                  ; (AR_ERR_SERVICE: otra ventana, encima)
        CTL     CTL_DIBUJA
1$:
        jp      _ar_result
