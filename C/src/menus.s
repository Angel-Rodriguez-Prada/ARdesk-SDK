;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; menus.s - AR_SetMenus: los menús de una ventana. La tabla del sistema (DB
;; cuántos / DW título, x, opciones), aquí: la x de cada título sale de lo que
;; miden los de antes. Una ventana con menús, como mucho (SIS V_MENUS).

        .module ar_menus
        .include "ar.inc"
        .globl  _ar_result

MENUS_MAX       = 8

        .area   _DATA
table:  .ds     1 + MENUS_MAX * 6
next_x: .ds     2

        .area   _CODE
_AR_SetMenus::
        ld      hl, #3
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      a, d
        or      a, e
        jr      Z, set                  ; (0: sin menús)
        xor     a, a
        ld      (table), a
        ld      hl, #16
        ld      (next_x), hl
        ld      hl, #table + 1
one:                                    ; DE = AR_Menu, HL = la tabla
        push    hl
        ex      de, hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)                 ; DE = el título
        inc     hl
        ld      c, (hl)
        inc     hl
        ld      b, (hl)                 ; BC = las opciones
        inc     hl
        ex      (sp), hl                ; HL = la tabla
        ld      a, d
        or      a, e
        jr      Z, last
        ld      a, (table)
        cp      a, #MENUS_MAX
        jr      NC, last
        inc     a
        ld      (table), a
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        ld      a, (next_x)
        ld      (hl), a
        inc     hl
        ld      a, (next_x + 1)
        ld      (hl), a
        inc     hl
        ld      (hl), c
        inc     hl
        ld      (hl), b
        inc     hl
        push    hl
        ex      de, hl
        SIS     SIS_T_ANCHO             ; BC = lo que mide
        ld      hl, (next_x)
        add     hl, bc
        ld      bc, #16 + 7             ; (16 entre dos; de 8 en 8)
        add     hl, bc
        ld      a, l
        and     a, #0xF8
        ld      l, a
        ld      (next_x), hl
        pop     hl
        pop     de                      ; el siguiente
        jr      one
last:
        pop     de
        ld      de, #table
set:
        ld      hl, #2
        add     hl, sp
        ld      l, (hl)
        ld      h, #0
        SIS     SIS_V_MENUS
        jp      _ar_result
