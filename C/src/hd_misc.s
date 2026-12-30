;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_misc.s - AR_SetPalette, AR_GetWidths (solo la HD).

        .module ar_hd_misc
        .include "ar.inc"
        .globl  _ar_result, _ar_hd_only

        .area   _CODE
_AR_SetPalette::                        ; (16 colores de 3 bytes, o 0)
        call    _ar_hd_only
        pop     bc
        pop     hl
        push    hl
        push    bc
        CTL     CTL_PALETA
        jp      _ar_result
_AR_GetWidths::                         ; (256 bytes)
        call    _ar_hd_only
        pop     bc
        pop     hl
        push    hl
        push    bc
        SIS     SIS_T_ANCHOS
        jp      _ar_result
