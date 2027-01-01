;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; inside.s - _ar_inside (AR_inside, el ratón): lo de dentro
;; de la ventana, desde el punto donde el sistema empieza a dibujar. En la
;; clásica es la x de V_DENTRO_EN de 4 en 4, hacia la derecha (sis3.asm,
;; c3_origen; docs/interfaz-pantalla.md, 18.5); en la HD, la misma.

        .module ar_inside
        .include "ar.inc"
        .globl  _AR_screen

        .area   _CODE
_ar_inside::                            ; DE = 8 bytes: x, y, ancho, alto
        push    de
        SIS     SIS_V_DENTRO_EN
        pop     hl
        ret     C
        ld      a, (_AR_screen + 3)
        or      a, a
        ret     NZ                      ; (la HD)
        sub     a, (hl)                 ; (A era 0)
        and     a, #3
        ret     Z                       ; C = lo que falta hasta el múltiplo
        ld      c, a
        add     a, (hl)
        ld      (hl), a
        inc     hl
        jr      NC, 1$
        inc     (hl)
1$:
        inc     hl
        inc     hl
        inc     hl
        ld      a, (hl)                 ; el ancho, lo mismo de menos
        sub     a, c
        ld      (hl), a
        inc     hl
        ld      a, (hl)
        sbc     a, #0
        ld      (hl), a
        or      a, a                    ; (sin carry)
        ret
