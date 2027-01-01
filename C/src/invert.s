;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; invert.s - AR_Invert: los colores de un trozo, al revés; otra vez, como
;; estaba (CTL CURSOR): el cursor de escribir.

        .module ar_invert
        .include "ar.inc"
        .globl  _ar_result, _ar_can_show, _ar_into, _AR_screen

        .area   _CODE
_AR_Invert::                            ; (x, y, ancho, alto)
        push    ix
        ld      ix, #4
        add     ix, sp
        ld      a, (_ar_into)           ; en un dibujo: en la clásica, el
        or      a, a                    ; sistema lo haría en la ventana
        jr      Z, 2$
        ld      a, (_AR_screen + 3)
        or      a, a
        jr      NZ, 3$
        inc     a                       ; AR_ERR_SERVICE
        scf
        jr      1$
2$:
        call    _ar_can_show
        jr      NZ, 1$
3$:
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        ld      e, 2 (ix)
        ld      d, 3 (ix)
        ld      c, 4 (ix)
        ld      b, 5 (ix)
        push    hl
        ld      l, 6 (ix)
        ld      h, 7 (ix)
        ex      (sp), hl
        pop     ix
        CTL     CTL_CURSOR
        xor     a, a
1$:
        pop     ix
        jp      _ar_result
