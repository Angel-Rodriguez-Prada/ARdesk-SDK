;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; shapes.s - AR_FillRect, AR_DrawFrame, AR_DrawLine: los parámetros están en
;; la pila como en la orden (DB color / DW, DW, DW, DW).

        .module ar_shapes
        .include "ar.inc"
        .globl  _ar_draw

        .area   _DATA
order:  .ds     11                      ; (la orden y DO_FIN)

        .area   _CODE
_AR_FillRect::
        ld      a, #DO_RECT
        jr      shape
_AR_DrawFrame::
        ld      a, #DO_MARCO
        jr      shape
_AR_DrawLine::
        ld      a, #DO_RAYA
shape:
        ld      hl, #2
        add     hl, sp
        ld      de, #order
        ld      (de), a
        inc     de
        ld      bc, #9
        ldir
        xor     a, a                    ; DO_FIN
        ld      (de), a
        ld      hl, #order
        jp      _ar_draw
