;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; topagain.s - _ar_top_again: al quitar una ventana (también la del selector de
;; ficheros), la clásica no toma las medidas de la que queda arriba hasta que
;; acaba de dar los AR_EV_DRAW: lo que se dibujara antes iría contado desde la
;; que ya no está. Aquí, en el momento. Conserva todos los registros.

        .module ar_topagain
        .include "ar.inc"

        .area   _CODE
_ar_top_again::
        push    af
        push    bc
        push    de
        push    hl
        SIS     SIS_V_ACTIVA            ; HL = la de arriba (0: ninguna)
        ld      a, h
        or      a, l
        jr      Z, 1$
        xor     a, a                    ; (no V_MEDIDAS_QUEDA)
        SIS     SIS_V_MEDIDAS
1$:
        pop     hl
        pop     de
        pop     bc
        pop     af
        ret
