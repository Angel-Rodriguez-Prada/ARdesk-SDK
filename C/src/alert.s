;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; alert.s - AR_Alert: el botón, desde 0, o 255 si no se ha podido.

        .module ar_alert
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_Alert::
        pop     bc
        pop     hl
        pop     de
        push    de
        push    hl
        push    bc
_ar_alert::                             ; HL = el texto, DE = los botones
        SIS     SIS_D_AVISO
        push    af
        call    _ar_result
        pop     af
        ld      l, a
        ret     NC
        ld      l, #0xFF
        ret
