;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fdelete.s - AR_DeleteFile, AR_RenameFile.

        .module ar_fdelete
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_DeleteFile::
        pop     bc
        pop     de
        push    de
        push    bc
        SIS     SIS_F_BORRA
        jp      _ar_result
_AR_RenameFile::
        pop     bc
        pop     de
        pop     hl
        push    hl
        push    de
        push    bc
        SIS     SIS_F_RENOMBRA
        jp      _ar_result
