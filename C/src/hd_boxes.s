;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_boxes.s - AR_DrawBoxes (solo la HD): muchos rectángulos de una vez
;; (DO_CAJAS), de BOXES en BOXES.

        .module ar_hd_boxes
        .include "ar.inc"
        .globl  _ar_draw, _ar_hd_only

BOXES           = 24

        .area   _DATA
order:  .ds     10 + 10 * BOXES + 1     ; DO_CAJAS / DB cuántas / DW x, y,
                                        ; ancho, alto / DO_RECT... / DO_FIN
boxes:  .ds     2
left:   .ds     2

        .area   _CODE
_AR_DrawBoxes::                         ; (x, y, ancho, alto, cajas, cuántas)
        call    _ar_hd_only
        ld      hl, #2
        add     hl, sp
        ld      de, #order + 2
        ld      bc, #8
        ldir
        ld      de, #boxes
        ld      c, #4
        ldir
1$:
        ld      hl, (left)              ; las de esta vez
        ld      de, #BOXES
        or      a, a
        sbc     hl, de
        jr      NC, 2$
        add     hl, de
        ex      de, hl
        ld      hl, #0
2$:
        ld      (left), hl
        ld      a, e
        ld      (order + 1), a
        ld      hl, (boxes)
        ld      de, #order + 10
        or      a, a
        jr      Z, 4$
3$:
        ex      de, hl
        ld      (hl), #DO_RECT
        inc     hl
        ex      de, hl
        ld      bc, #9                  ; (AR_Box: el color, x, y, ancho, alto)
        ldir
        dec     a
        jr      NZ, 3$
4$:
        ld      (de), a                 ; DO_FIN
        ld      (boxes), hl
        ld      hl, #order
        ld      (hl), #DO_CAJAS
        call    _ar_draw
        ld      a, l
        or      a, a
        ret     NZ
        ld      hl, (left)
        ld      a, h
        or      a, l
        jr      NZ, 1$
        ld      l, a
        ret
