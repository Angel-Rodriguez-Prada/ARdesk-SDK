;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; mouse.s - AR_GetMouse (AR_Mouse: los botones, x e y desde lo de dentro de
;; la ventana), AR_GetModifiers.

        .module ar_mouse
        .include "ar.inc"
        .globl  _AR_screen, _ar_inside

        .area   _DATA
inside: .ds     8

        .area   _CODE
_AR_GetMouse::
        ld      hl, #0                  ; (sin ventana: las de la pantalla)
        ld      (inside + 0), hl
        ld      (inside + 2), hl
        ld      de, #inside
        call    _ar_inside
        SIS     SIS_EV_RATON            ; HL = x; la y, en E (la HD, en DE)
        ld      c, a
        ld      a, (_AR_screen + 3)
        or      a, a
        jr      NZ, 1$
        ld      d, a
1$:
        push    de
        ld      de, (inside + 0)
        or      a, a
        sbc     hl, de
        ex      de, hl                  ; DE = x
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      (hl), c
        inc     hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        ex      (sp), hl                ; HL = la y
        ld      de, (inside + 2)
        or      a, a
        sbc     hl, de
        ex      de, hl
        pop     hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        ld      l, c
        ret
_AR_GetModifiers::
        SIS     SIS_EV_TECLADO
        ld      l, a
        ret
