;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fixed.s - AR_DrawFixed: la letra de 80 columnas (DO_FIJA). Todos los
;; códigos valen, también el 0: se dice cuántas letras.

        .module ar_fixed
        .include "ar.inc"
        .globl  _ar_draw

FIXED_MAX       = 80

        .area   _DATA
order:  .ds     9 + FIXED_MAX + 1       ; (y DO_FIN)

        .area   _CODE
_AR_DrawFixed::                         ; (x, y, texto, cuántas, tinta, fondo,
        ld      hl, #9                  ; estilo)
        add     hl, sp
        ld      de, #order + 1          ; la tinta, el fondo, el estilo
        ld      bc, #3
        ldir
        ld      hl, #2
        add     hl, sp
        ld      c, #4                   ; x, y
        ldir
        ld      c, (hl)                 ; BC = el texto
        inc     hl
        ld      b, (hl)
        inc     hl
        ld      a, (hl)                 ; cuántas
        cp      a, #FIXED_MAX
        jr      C, 1$
        ld      a, #FIXED_MAX
1$:
        ld      (de), a
        inc     de
        ld      h, b
        ld      l, c
        ld      c, a
        ld      b, #0
        or      a, a
        jr      Z, 2$
        ldir
2$:
        xor     a, a                    ; DO_FIN
        ld      (de), a
        ld      hl, #order
        ld      (hl), #DO_FIJA
        jp      _ar_draw
