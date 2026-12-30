;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; dialog.s - AR_ShowDialog: un diálogo del sistema (DG_*, src/sis.inc) -> el
;; botón, o 255.

        .module ar_dialog
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_ShowDialog::
        pop     bc
        pop     hl
        push    hl
        push    bc
        SIS     SIS_D_DIALOGO
        push    af
        call    _ar_result
        pop     af
        ld      l, a
        ret     NC
        ld      l, #0xFF
        ret
