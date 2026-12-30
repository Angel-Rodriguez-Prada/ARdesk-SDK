;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; openwin.s - AR_OpenWindow: la descripción (AR_Window) es la ventana de la
;; HD (30 bytes, la y y los altos de 16 bits); para la clásica se pasa a la
;; suya (27 bytes: VA_*, src/ventana.inc).

        .module ar_openwin
        .include "ar.inc"
        .globl  _AR_screen, _ar_result

        .area   _DATA
win:    .ds     30

        .area   _CODE
_AR_OpenWindow::
        ld      hl, #2
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      de, #win
        ld      bc, #29
        ldir
        xor     a, a
        ld      (de), a                 ; (su número: lo pone el sistema)
        ;; AR_CENTER
        ld      hl, (win + 0)
        ld      de, (win + 4)
        ld      bc, (_AR_screen + 0)
        call    center
        ld      a, l                    ; (la x, de 8 en 8)
        and     a, #0xF8
        ld      l, a
        ld      (win + 0), hl
        ld      hl, (win + 2)
        ld      de, (win + 6)
        ld      bc, (_AR_screen + 2)
        call    center
        ld      (win + 2), hl
        ;; La clásica: la y y los altos, en un byte
        ld      a, (_AR_screen + 3)
        or      a, a
        jr      NZ, 1$
        ld      de, #win + 3
        ld      hl, #win + 4
        ld      bc, #3                  ; el ancho, el alto
        ldir
        inc     hl
        ld      c, #8                   ; el título ... el alto mínimo
        ldir
        inc     hl
        ld      c, #13                  ; las barras, el número
        ldir
1$:
        ld      hl, #win
        ld      de, #0                  ; (sin copia)
        SIS     SIS_V_ABRE
        push    af
        call    _ar_result
        pop     af
        ld      l, a
        ret     NC
        ld      l, #0
        ret

;; HL = la x o la y, DE = lo que ocupa, BC = la pantalla -> HL
center:
        ld      a, h
        cp      a, #0x80
        ret     NZ
        ld      a, l
        or      a, a
        ret     NZ
        ld      h, b
        ld      l, c
        sbc     hl, de                  ; (sin carry: OR A)
        jr      NC, 1$
        ld      hl, #0                  ; (no cabe: desde el principio)
1$:
        srl     h
        rr      l
        ret
