;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; menus.s - AR_SetMenus: los menús de una ventana. La tabla del sistema (DB
;; cuántos / DW título, x, opciones), aquí: la x de cada título sale de lo que
;; miden los de antes. Una ventana con menús, como mucho (SIS V_MENUS).

        .module ar_menus
        .include "ar.inc"
        .globl  _ar_result, _ar_which, _ar_tr, _ar_windows

MENUS_MAX       = 8

        .area   _DATA
table:  .ds     1 + MENUS_MAX * 6
next_x: .ds     2
window: .ds     2
_ar_menus::     .ds     2
_ar_menus_win:: .ds     1

        .area   _CODE
_AR_SetMenus::
        ld      hl, #3
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        dec     hl
        dec     hl
        ld      l, (hl)
        call    _ar_which
_ar_set_menus::                         ; HL = la ventana, DE = los menús
        ld      a, l                    ; ¿la hay?
        cp      a, #WINDOWS
        jr      NC, 2$
        ld      (window), hl
        ld      bc, #_ar_windows
        add     hl, hl
        add     hl, bc
        ld      a, (hl)
        inc     hl
        or      a, (hl)
        jr      NZ, 3$
2$:
        ld      a, #E_SERVICIO
        scf
        jp      _ar_result
3$:
        ld      hl, (window)
        ld      a, d                    ; quitarlos: solo los suyos
        or      a, e
        jr      NZ, 4$
        ld      a, (_ar_menus_win)
        cp      a, l
        ld      a, #0
        jp      NZ, _ar_result          ; (con A = 0: _ar_result, sin carry)
4$:
        ld      (_ar_menus), de         ; (los atajos: run.s)
        ex      de, hl
        ld      a, #TR_MENUS
        call    _ar_tr
        ex      de, hl
        ld      a, d
        or      a, e
        jr      Z, 1$
        ld      a, l
1$:
        ld      (_ar_menus_win), a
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
        ld      hl, (window)
        SIS     SIS_V_MENUS
        jp      _ar_result
