;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fclose.s - AR_CloseFile.

        .module ar_fclose
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_CloseFile::
        ld      hl, #2
        add     hl, sp
        ld      b, (hl)
        SIS     SIS_F_CIERRA
        jp      _ar_result
