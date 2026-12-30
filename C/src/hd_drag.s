;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_drag.s - AR_DragBox (solo la HD): un contorno sigue al ratón mientras se
;; mantiene el botón (SIS ARRASTRA). El sistema da dónde queda el puntero; aquí,
;; dónde queda el contorno: lo que se ha movido el puntero, sin salir de la
;; pantalla (como lo pinta él).

        .module ar_hd_drag
        .include "ar.inc"
        .globl  _ar_result, _ar_inside, _AR_screen

        .area   _DATA
inside: .ds     8
box:    .ds     8                       ; x, y (de la pantalla), ancho, alto
start:  .ds     4                       ; el puntero, al empezar

        .area   _CODE
_AR_DragBox::                           ; (rectángulo, botón: 1 o 2)
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      de, #box
        ld      bc, #8
        ldir
        ld      a, (_AR_screen + 3)     ; (la clásica)
        or      a, a
        jp      Z, wrong
        ld      hl, (box + 4)           ; de 1 a 127 de ancho y a 255 de alto
        ld      a, h
        or      a, a
        jp      NZ, wrong
        or      a, l
        jp      Z, wrong
        jp      M, wrong
        ld      hl, (box + 6)
        ld      a, h
        or      a, a
        jp      NZ, wrong
        or      a, l
        jp      Z, wrong
        ld      de, #inside             ; a la pantalla
        call    _ar_inside
        jp      C, failed
        ld      hl, (box + 0)
        ld      de, (inside + 0)
        add     hl, de
        ld      (box + 0), hl
        ld      hl, (box + 2)
        ld      de, (inside + 2)
        add     hl, de
        ld      (box + 2), hl
        SIS     SIS_EV_RATON
        ld      (start + 0), hl
        ld      (start + 2), de
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)                 ; el botón: el derecho, el bit 7
        and     a, #2
        rrca
        rrca
        ld      hl, #box + 4
        or      a, (hl)
        ld      b, a
        ld      a, (box + 6)
        ld      c, a
        ld      hl, (box + 0)
        ld      de, (box + 2)
        SIS     SIS_ARRASTRA
        jp      C, failed
        or      a, a
        jr      Z, still
        push    de                      ; dónde queda la esquina
        ld      de, #box + 0
        ld      bc, #_AR_screen + 0
        call    axis
        pop     hl
        ld      de, #box + 2
        ld      bc, #_AR_screen + 2
        call    axis
        ld      hl, (box + 0)           ; a lo de dentro de la ventana
        ld      de, (inside + 0)
        or      a, a
        sbc     hl, de
        ld      (box + 0), hl
        ld      hl, (box + 2)
        ld      de, (inside + 2)
        or      a, a
        sbc     hl, de
        ld      (box + 2), hl
        pop     bc
        pop     de                      ; (el rectángulo)
        push    de
        push    bc
        ld      hl, #box
        ld      bc, #4
        ldir
        xor     a, a
        call    _ar_result
        ld      l, #1
        ret
still:
        jp      _ar_result              ; (0, sin error)
wrong:
        ld      a, #E_SERVICIO
        scf
failed:
        call    _ar_result
        ld      l, #0
        ret

;; HL = dónde ha acabado el puntero, DE = la x o la y de la esquina (en box; su
;; tamaño, 4 más allá, y el puntero al empezar, 8), BC = lo de la pantalla
axis:
        push    bc
        push    de
        ex      de, hl
        ld      bc, #8
        add     hl, bc
        ld      c, (hl)
        inc     hl
        ld      b, (hl)
        ex      de, hl
        or      a, a
        sbc     hl, bc                  ; lo que se ha movido
        pop     de
        ex      de, hl
        ld      c, (hl)
        inc     hl
        ld      b, (hl)
        dec     hl
        ex      de, hl
        add     hl, bc
        bit     7, h
        jr      Z, 1$
        pop     bc
        ld      hl, #0
        jr      3$
1$:
        ex      (sp), hl                ; el sitio más lejano: la pantalla menos
        ld      a, (hl)                 ; el tamaño
        inc     hl
        ld      h, (hl)
        ld      l, a
        push    de
        inc     de
        inc     de
        inc     de
        inc     de
        ld      a, (de)
        pop     de
        ld      c, a
        ld      b, #0
        or      a, a
        sbc     hl, bc
        pop     bc                      ; BC = la esquina nueva
        or      a, a
        sbc     hl, bc
        jr      NC, 2$
        add     hl, bc
        jr      3$
2$:
        ld      h, b
        ld      l, c
3$:
        ex      de, hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        ret
