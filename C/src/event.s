;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; event.s - AR_NextEvent, AR_PollEvent: el evento, en AR_Event (13 bytes):
;;   0 el tipo, 1 C, 2 HL, 4 la ventana, 5 x, 7 y, 9 x e 11 y de la pantalla

        .module ar_event
        .include "ar.inc"
        .globl  _AR_screen, _ar_inside

        .area   _DATA
inside: .ds     8                       ; (_ar_inside: x, y, ancho, alto)
ev_y:   .ds     2

        .area   _CODE
_AR_NextEvent::
        SIS     SIS_EV_SIGUIENTE
        jr      fill
_AR_PollEvent::
        SIS     SIS_EV_MIRA
fill:
        ld      b, a                    ; B = el tipo, C = el dato
        ld      a, (_AR_screen + 3)     ; la y: E; en la HD, DE
        or      a, a
        jr      NZ, 1$
        ld      d, a
1$:
        ld      (ev_y), de
        ex      de, hl                  ; DE = el HL del evento
        ld      hl, #2
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a                    ; HL = el AR_Event
        ld      (hl), b
        inc     hl
        ld      (hl), c
        inc     hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        push    hl                      ; (la ventana y lo de detrás, a 0)
        push    bc
        ld      bc, #0x0900
2$:
        ld      (hl), c
        inc     hl
        djnz    2$
        pop     bc
        pop     hl                      ; HL = la ventana
        ld      a, b
        cp      a, #6                   ; AR_EV_CLOSE
        jr      Z, ev_close
        cp      a, #9                   ; AR_EV_RESIZE
        jr      Z, ev_window
        cp      a, #10                  ; AR_EV_DRAW
        jr      Z, ev_window
        cp      a, #2                   ; AR_EV_CLICK
        jr      Z, ev_click
        cp      a, #3                   ; AR_EV_RIGHT_CLICK
        jr      Z, ev_click
        ld      l, b
        ret
ev_window:
        ld      (hl), e
        ld      l, b
        ret
ev_close:                               ; la de arriba: en la clásica, el HL de
        push    bc                      ; este evento no es la ventana
        push    hl
        SIS     SIS_V_ACTIVA
        ld      a, l
        pop     hl
        pop     bc
        ld      (hl), a
        ld      l, b
        ret

ev_click:                               ; DE = la x de la pantalla
        push    bc
        push    hl
        push    de
        SIS     SIS_V_ACTIVA            ; la de arriba: la del clic
        ld      a, l
        pop     de
        pop     hl
        ld      (hl), a
        inc     hl
        push    hl
        push    de
        ld      hl, #0                  ; (sin ventana: tal como llega)
        ld      (inside + 0), hl
        ld      (inside + 2), hl
        ld      de, #inside
        call    _ar_inside
        pop     hl                      ; HL = la x
        push    hl
        ld      de, (inside + 0)
        or      a, a
        sbc     hl, de
        ex      de, hl                  ; DE = la x, desde lo de dentro
        pop     bc                      ; BC = la x de la pantalla
        pop     hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        push    hl
        push    bc
        ld      hl, (ev_y)
        ld      de, (inside + 2)
        or      a, a
        sbc     hl, de
        ex      de, hl
        pop     bc
        pop     hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        ld      (hl), c
        inc     hl
        ld      (hl), b
        inc     hl
        ld      de, (ev_y)
        ld      (hl), e
        inc     hl
        ld      (hl), d
        pop     bc
        ld      l, b
        ret
