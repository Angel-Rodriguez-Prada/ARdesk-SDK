;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; text.s - AR_DrawText, AR_DrawTextColor: la orden DO_TEXTO lleva el texto
;; dentro (120 letras como mucho).

        .module ar_text
        .include "ar.inc"
        .globl  _ar_draw

TXT_MAX         = 120
AR_BLACK        = 1
AR_C_WINDOW     = 16

        .area   _DATA
order:  .ds     8 + TXT_MAX + 2         ; (el 0 del texto y DO_FIN)

        .area   _CODE
_AR_DrawText::
        ld      hl, #(AR_C_WINDOW * 256) + AR_BLACK
        ld      (order + 1), hl
        xor     a, a
        ld      (order + 3), a
        jr      text
_AR_DrawTextColor::
        ld      hl, #8
        add     hl, sp
        ld      de, #order + 1          ; la tinta, el fondo, el estilo
        ld      bc, #3
        ldir
text:
        ld      a, #DO_TEXTO
        ld      (order), a
        ld      hl, #2
        add     hl, sp
        ld      de, #order + 4          ; x, y
        ld      bc, #4
        ldir
        ld      a, (hl)                 ; el texto
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      b, #TXT_MAX
1$:
        ld      a, (hl)
        or      a, a
        jr      Z, 2$
        ld      (de), a
        inc     hl
        inc     de
        djnz    1$
2$:
        xor     a, a                    ; (el final del texto y DO_FIN)
        ld      (de), a
        inc     de
        ld      (de), a
        ld      hl, #order
        jp      _ar_draw
