;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; scroll.s - AR_SetScroll, AR_SetButtons: las barras y los botones de una
;; ventana abierta.

        .module ar_scroll
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_SetScroll::
        call    params
        SIS     SIS_V_BARRAS
        jp      _ar_result
_AR_SetButtons::
        call    params
        SIS     SIS_V_BOTONES
        jp      _ar_result
params:                                 ; HL = la ventana, DE = el segundo
        ld      hl, #5
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      hl, #4
        add     hl, sp
        ld      l, (hl)
        ld      h, #0
        ret
