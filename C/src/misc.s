;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; misc.s - AR_About, AR_Wait, AR_GetVersion.

        .module ar_misc
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_About::
        pop     bc
        pop     hl
        push    hl
        push    bc
        SIS     SIS_D_ACERCA
        jp      _ar_result
_AR_Wait::
        ld      hl, #2
        add     hl, sp
        ld      a, (hl)
        SIS     SIS_ESPERA
        ret
_AR_GetVersion::
        SIS     0
        ld      l, a
        ret
