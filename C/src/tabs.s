;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; tabs.s - Las pestañas (CTL PEST_*, src/base/lib/pestanas.inc).

        .module ar_tabs
        .include "ar.inc"
        .globl  _ar_result, _AR_event, _ar_can_show, _ar_later

PS_ELEGIDA      = 7
PS_CAMBIA       = 14            ; (de la librería: las funciones del programa)
PS_CIERRA       = 16

        .area   _CODE
_AR_DrawTabs::
        call    enter
        call    _ar_can_show
        jr      NZ, 1$
        CTL     CTL_PEST_DIBUJA
        jr      2$
1$:                                     ; tapada: se verá cuando le toque
        call    _ar_later
2$:
        pop     ix
        xor     a, a                    ; (lo que devuelve el sistema al
        jp      _ar_result              ; dibujar no es un error)

_AR_SelectTab::
        call    enter
        ld      hl, #6
        add     hl, sp
        ld      c, (hl)
        call    _ar_can_show
        ld      a, c
        jr      Z, 1$
        ld      PS_ELEGIDA (ix), a
        call    _ar_later
        jr      2$
1$:
        CTL     CTL_PEST_ELIGE
2$:
        pop     ix
        xor     a, a
        jp      _ar_result

enter:
        pop     de
        push    ix
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        push    hl
        pop     ix
        push    de
        ret

;; ---- Las de una ventana (run.s). HL = las pestañas (0, ninguna). Conservan
;; IX ----
_ar_tabs_draw::
        ld      a, h
        or      a, l
        ret     Z
        push    ix
        push    hl
        pop     ix
        CTL     CTL_PEST_DIBUJA
        pop     ix
        ret

;; Carry: el clic era suyo; HL = la función (0, no)
_ar_tabs_event::
        ld      a, h
        or      a, l
        ret     Z
        ld      a, (_AR_event)
        cp      a, #EV_CLICK
        jr      Z, 1$
        or      a, a
        ret
1$:
        push    ix
        push    hl
        pop     ix
        ld      hl, (_AR_event + EVO_SCREEN_X)
        ld      de, (_AR_event + EVO_SCREEN_Y)
        CTL     CTL_PEST_CLIC
        jr      NC, 4$
        ld      l, a
        ld      h, #0
        ld      (_AR_event + EVO_VALUE), hl
        ld      l, h
        ld      a, b
        cp      a, #2                   ; (las flechas: ya está)
        jr      Z, 3$
        or      a, a
        jr      NZ, 2$
        ld      a, (_AR_event + EVO_VALUE)
        cp      a, PS_ELEGIDA (ix)      ; (la que ya lo estaba)
        jr      Z, 3$
        CTL     CTL_PEST_ELIGE
        ld      l, PS_CAMBIA (ix)
        ld      h, PS_CAMBIA + 1 (ix)
        jr      3$
2$:
        ld      l, PS_CIERRA (ix)
        ld      h, PS_CIERRA + 1 (ix)
3$:
        scf
4$:
        pop     ix
        ret
