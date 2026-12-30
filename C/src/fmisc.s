;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fmisc.s - AR_GetFolder (la carpeta de ARdesk), AR_GetDosError.

        .module ar_fmisc
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_GetFolder::
        pop     bc
        pop     de
        push    de
        push    bc
        SIS     SIS_F_RUTA_ARDESK
        jp      _ar_result
_AR_GetDosError::
        SIS     SIS_F_ERROR
        ld      l, a
        ret
