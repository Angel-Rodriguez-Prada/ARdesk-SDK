;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fexists.s - AR_FileExists: 1 si se puede abrir para leer.

        .module ar_fexists
        .include "ar.inc"

        .area   _CODE
_AR_FileExists::
        pop     bc
        pop     de
        push    de
        push    bc
        ld      a, #1
        SIS     SIS_F_ABRE
        ld      l, #0
        ret     C
        SIS     SIS_F_CIERRA
        ld      l, #1
        ret
