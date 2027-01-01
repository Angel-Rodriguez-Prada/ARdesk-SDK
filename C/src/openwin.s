;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; openwin.s - AR_OpenWindow: de la AR_Window del programa a la estructura del
;; sistema. Se hace como la de la HD (30 bytes, la y y los altos de 16 bits);
;; para la clásica se pasa a la suya (27 bytes: VA_*, src/ventana.inc). La
;; AR_Window se queda donde está: run.s la lee cada vez.

        .module ar_openwin
        .include "ar.inc"
        .globl  _AR_screen, _ar_result
        .globl  _ar_windows, _ar_texts, _ar_window, _ar_main, _ar_quit, _ar_draw_window, _ar_set_menus, _ar_tr, _ar_depth, _ar_back

        .area   _DATA
win:    .ds     30
before: .ds     1                       ; la que era la de ahora

        .area   _CODE
_AR_OpenWindow::
        push    ix
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      a, #TR_WINDOW
        call    _ar_tr
        push    hl
        pop     ix
        ld      de, #win + 8            ; el título
        ldi
        ldi
        ld      de, #win + 4            ; el ancho y el alto
        ld      bc, #4
        ldir
        ld      e, (hl)                 ; la x
        inc     hl
        ld      d, (hl)
        inc     hl
        push    hl
        ld      hl, (win + 4)
        ld      bc, (_AR_screen + 0)
        call    place
        ld      a, l                    ; (de 8 en 8)
        and     a, #0xF8
        ld      l, a
        ld      (win + 0), hl
        pop     hl
        ld      e, (hl)                 ; la y
        inc     hl
        ld      d, (hl)
        ld      hl, (win + 6)
        ld      bc, (_AR_screen + 2)
        call    place
        ld      (win + 2), hl
        ;; Las piezas: las que se piden (AR_W_FIXED, al revés que la del
        ;; sistema) y las que salen de lo demás
        ld      l, W_BUTTONS (ix)
        ld      h, W_BUTTONS + 1 (ix)
        ld      (win + 11), hl
        ld      a, h
        or      a, l
        ld      a, W_PARTS (ix)
        jr      Z, 1$
        or      a, #1
1$:
        xor     a, #16
        ld      c, a
        ld      a, W_STATUS (ix)
        or      a, W_STATUS + 1 (ix)
        jr      Z, 2$
        set     1, c
2$:
        ld      a, W_MENUS (ix)
        or      a, W_MENUS + 1 (ix)
        jr      Z, 3$
        set     6, c
3$:
        ld      a, c
        ld      (win + 10), a
        push    ix
        pop     hl
        ld      de, #W_MIN
        add     hl, de
        ld      de, #win + 13           ; lo mínimo y las barras
        ld      bc, #16
        ldir
        xor     a, a
        ld      (de), a                 ; (su número: lo pone el sistema)
        ;; La clásica: la y y los altos, en un byte
        ld      a, (_AR_screen + 3)
        or      a, a
        jr      NZ, 4$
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
4$:
        ld      hl, #win
        ld      de, #0                  ; (sin copia)
        SIS     SIS_V_ABRE
        jr      C, error
        ld      c, a
        ld      a, (_ar_window)
        ld      (before), a
        ld      l, c
        ld      h, #0
        ld      (_ar_window), hl        ; (y _ar_covered)
        ld      a, (_ar_main)
        or      a, a
        jr      NZ, 5$
        ld      a, c
        ld      (_ar_main), a
        ld      hl, #_ar_quit
        ld      a, (hl)
        cp      a, #2                   ; (cerrada la única y abierta otra: sigue)
        jr      NZ, 5$
        ld      (hl), #0
5$:
        ld      b, #0
        ld      hl, #_ar_windows
        add     hl, bc
        add     hl, bc
        push    ix
        pop     de
        ld      (hl), e
        inc     hl
        ld      (hl), d
        ld      hl, #_ar_texts
        add     hl, bc
        add     hl, bc
        ld      a, W_STATUS (ix)
        ld      (hl), a
        inc     hl
        ld      a, W_STATUS + 1 (ix)
        ld      (hl), a
        push    bc
        ld      e, W_MENUS (ix)
        ld      d, W_MENUS + 1 (ix)
        ld      a, d
        or      a, e
        ld      l, c
        ld      h, b
        call    NZ, _ar_set_menus
        pop     bc
        push    bc
        ld      a, c
        call    _ar_draw_window
        ld      a, (_ar_depth)          ; la ventana de ahora sigue siendo la de
        or      a, a                    ; la función que la ha abierto
        ld      a, (before)
        call    NZ, _ar_back
        pop     bc
        pop     ix
        xor     a, a
        push    bc
        call    _ar_result
        pop     bc
        ld      l, c
        ret
error:
        pop     ix
        call    _ar_result
        ld      l, #0
        ret

;; DE = la x o la y, HL = lo que ocupa, BC = la pantalla -> HL (0: en medio;
;; AR_EDGE, 8000h: 0)
place:
        ex      de, hl
        ld      a, h
        or      a, l
        jr      Z, 2$
        ld      a, h
        cp      a, #0x80
        ret     NZ
        ld      a, l
        or      a, a
        ret     NZ
1$:
        ld      hl, #0
        ret
2$:
        ld      h, b
        ld      l, c
        sbc     hl, de                  ; (sin carry: OR A)
        jr      C, 1$                   ; (no cabe: desde el principio)
        srl     h
        rr      l
        ret
