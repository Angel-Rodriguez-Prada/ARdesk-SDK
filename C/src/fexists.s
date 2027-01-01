;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fexists.s - AR_FileExists: 1 si se puede abrir para leer.

        .module ar_fexists
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_FileExists::
        pop     bc
        pop     de
        push    de
        push    bc
        ld      a, #1
        SIS     SIS_F_ABRE
        jr      C, 1$
        SIS     SIS_F_CIERRA
        xor     a, a
        call    _ar_result
        ld      l, #1
        ret
1$:
        call    _ar_result              ; (el porqué, en AR_error)
        ld      l, #0
        ret
