;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; ellipse.s - AR_DrawEllipse, AR_FillEllipse (DO_ELIPSE).

        .module ar_ellipse
        .include "ar.inc"
        .globl  _ar_draw

        .area   _DATA
order:  .ds     11

        .area   _CODE
_AR_DrawEllipse::
        xor     a, a
        jr      ellipse
_AR_FillEllipse::
        ld      a, #0x80                ; DO_LLENA
ellipse:
        ld      hl, #2
        add     hl, sp
        ld      de, #order + 1
        ld      bc, #9
        ldir
        ex      de, hl
        ld      (hl), b                 ; DO_FIN
        ld      hl, #order + 1
        or      a, (hl)
        ld      (hl), a
        dec     hl
        ld      (hl), #DO_ELIPSE
        jp      _ar_draw
