;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fixcol.s - AR_DrawFixedColors: la letra de 80 columnas con un color por
;; letra (DO_FIJA con DF_COLORES), en órdenes de 40.

        .module ar_fixcol
        .include "ar.inc"
        .globl  _ar_draw, _AR_screen

LETTERS         = 40                    ; (DO_FJ_COL)
FIXED_WIDTH     = 12                    ; (en AR_screen)
DF_COLORES      = 2

        .area   _DATA
order:  .ds     9 + 2 * LETTERS + 1     ; DO_FIJA / DB -, -, estilo / DW x, y /
text:   .ds     2                       ; DB bytes / letras, colores / DO_FIN
colors: .ds     2
left:   .ds     1

        .area   _CODE
_AR_DrawFixedColors::                   ; (x, y, texto, colores, cuántas)
        ld      hl, #2
        add     hl, sp
        ld      de, #order + 4
        ld      bc, #4
        ldir
        ld      de, #text
        ld      c, #5
        ldir
        ld      hl, #order
        ld      (hl), #DO_FIJA
        inc     hl
        ld      (hl), b
        inc     hl
        ld      (hl), b
        inc     hl
        ld      (hl), #DF_COLORES
1$:
        ld      a, (left)               ; las de esta vez
        ld      c, a
        sub     a, #LETTERS
        jr      C, 2$
        ld      c, #LETTERS
        jr      3$
2$:
        xor     a, a
3$:
        ld      (left), a
        ld      a, c
        add     a, a
        ld      (order + 8), a
        ld      de, #order + 9
        jr      Z, 4$
        ld      b, #0
        push    bc
        ld      hl, (text)
        ldir
        ld      (text), hl
        pop     bc
        push    bc
        ld      hl, (colors)
        ldir
        ld      (colors), hl
        pop     bc
4$:
        xor     a, a
        ld      (de), a                 ; DO_FIN
        ld      hl, #order
        call    _ar_draw
        ld      a, l
        or      a, a
        ret     NZ
        ld      a, (left)
        or      a, a
        ld      l, a
        ret     Z
        ld      hl, (order + 4)         ; (las que siguen, 40 letras más allá)
        ld      a, (_AR_screen + FIXED_WIDTH)
        ld      e, a
        ld      d, #0
        ld      b, #LETTERS
5$:
        add     hl, de
        djnz    5$
        ld      (order + 4), hl
        jr      1$
