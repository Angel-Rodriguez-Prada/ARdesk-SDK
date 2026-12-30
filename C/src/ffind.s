;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; ffind.s - AR_FindFirst, AR_FindNext: la ficha (AR_FileInfo) es la del DOS 2
;; (DOS2-PIS, 3.4).

        .module ar_ffind
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_FindFirst::
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      b, (hl)
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        SIS     SIS_F_PRIMERO
        jp      _ar_result
_AR_FindNext::
        pop     bc
        pop     hl
        push    hl
        push    bc
        SIS     SIS_F_SIGUIENTE
        jp      _ar_result
