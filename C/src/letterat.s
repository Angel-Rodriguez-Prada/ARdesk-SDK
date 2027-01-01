;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; letterat.s - AR_LetterAt: en qué letra de un texto cae una x (para poner el
;; cursor con un clic): la letra más cercana, de 0 a las que tiene.

        .module ar_letterat
        .include "ar.inc"

MAX             = 120

        .area   _DATA
part:   .ds     MAX + 1
before: .ds     2                       ; lo que miden las de antes

        .area   _CODE
_AR_LetterAt::                          ; (texto, x)
        push    ix
        ld      ix, #4
        add     ix, sp
        ld      hl, #0
        ld      (before), hl
        ld      bc, #0
1$:
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        add     hl, bc
        ld      a, (hl)
        or      a, a
        jr      Z, 9$
        ld      hl, #part
        add     hl, bc
        ld      (hl), a
        inc     hl
        ld      (hl), #0
        push    bc
        ld      hl, #part
        SIS     SIS_T_ANCHO             ; BC = hasta esta, con ella
        ld      hl, (before)
        ld      (before), bc
        add     hl, bc                  ; (la mitad de la letra: antes + ahora <
        ld      e, 2 (ix)               ; 2 * x, la siguiente)
        ld      d, 3 (ix)
        pop     bc
        bit     7, d
        jr      NZ, 9$
        or      a, a
        sbc     hl, de
        jr      C, 2$
        sbc     hl, de
        jr      C, 2$
        jr      NZ, 9$
2$:
        inc     c
        ld      a, c
        cp      a, #MAX
        jr      C, 1$
9$:
        ld      l, c
        pop     ix
        ret
