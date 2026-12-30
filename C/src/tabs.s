;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; tabs.s - Las pestañas (CTL PEST_*, src/base/lib/pestanas.inc).

        .module ar_tabs
        .include "ar.inc"
        .globl  _ar_result

PS_ELEGIDA      = 7

        .area   _CODE
_AR_DrawTabs::
        call    enter
        CTL     CTL_PEST_DIBUJA
        pop     ix
        jp      _ar_result

_AR_SelectTab::
        call    enter
        ld      hl, #6
        add     hl, sp
        ld      a, (hl)
        CTL     CTL_PEST_ELIGE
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

_AR_TabsEvent::
        call    enter
        ld      hl, #6
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      a, (hl)
        cp      a, #EV_CLICK
        jr      NZ, nothing
        push    hl
        ld      de, #EVO_SCREEN_X
        add     hl, de
        ld      c, (hl)
        inc     hl
        ld      b, (hl)
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      h, b
        ld      l, c
        CTL     CTL_PEST_CLIC
        pop     hl
        jr      NC, nothing
        ld      (hl), #0                ; (el evento, ya atendido)
        inc     hl
        inc     hl
        ld      (hl), a                 ; .value = la pestaña
        inc     hl
        ld      (hl), #0
        ld      c, a
        ld      a, b
        cp      a, #2                   ; (las flechas: ya está)
        jr      Z, nothing
        ld      l, #2                   ; AR_TAB_CLOSE
        or      a, a
        jr      NZ, 1$
        ld      a, c
        cp      a, PS_ELEGIDA (ix)      ; (la que ya lo estaba)
        jr      Z, nothing
        CTL     CTL_PEST_ELIGE
        ld      l, #1                   ; AR_TAB_SELECT
1$:
        pop     ix
        ret
nothing:
        pop     ix
        ld      l, #0
        ret
