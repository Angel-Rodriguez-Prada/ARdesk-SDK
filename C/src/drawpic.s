;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; drawpic.s - AR_DrawPicture, AR_DrawFigure, AR_MoveArea: los parámetros
;; están en la pila como en la orden.

        .module ar_drawpic
        .include "ar.inc"
        .globl  _ar_draw

        .area   _DATA
order:  .ds     15                      ; (la orden y DO_FIN)

        .area   _CODE
_AR_DrawPicture::
        ld      a, #DO_IMAGEN
        jr      picture
_AR_DrawFigure::
        ld      a, #DO_FIGURA
picture:
        ld      c, #13                  ; DB dibujo / DW sx, sy, x, y, w, h
        jr      copy
_AR_MoveArea::
        ld      a, #DO_MUEVE
        ld      c, #12                  ; DW x, y, w, h, adónde
copy:
        ld      b, #0
        ld      hl, #2
        add     hl, sp
        ld      de, #order
        ld      (de), a
        inc     de
        ldir
        xor     a, a                    ; DO_FIN
        ld      (de), a
        ld      hl, #order
        jp      _ar_draw
