;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_icon.s - AR_DrawSystemIcon (solo la HD): un icono de ARdesk (DO_ICONO).

        .module ar_hd_icon
        .include "ar.inc"
        .globl  _ar_draw, _ar_hd_only

        .area   _DATA
order:  .ds     8                       ; DO_ICONO / DB dibujo, estado / DW x, y /
                                        ; DO_FIN
        .area   _CODE
_AR_DrawSystemIcon::                    ; (icono, x, y, elegido)
        call    _ar_hd_only
        ld      hl, #2
        add     hl, sp
        ld      de, #order
        ld      a, #DO_ICONO
        ld      (de), a
        inc     de
        ldi                             ; el icono
        inc     de                      ; (el estado, luego)
        ld      bc, #4
        ldir
        ld      a, (hl)
        or      a, a
        jr      Z, 1$
        ld      a, #1
1$:
        ld      (order + 2), a
        xor     a, a
        ld      (de), a
        ld      hl, #order
        jp      _ar_draw
