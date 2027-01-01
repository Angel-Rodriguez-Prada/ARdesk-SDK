;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; window.s - AR_CloseWindow, AR_RedrawWindow, AR_SetTitle, AR_SetStatus: las
;; ventanas abiertas. La ventana 0: la de ahora (la de la función que está en
;; marcha).

        .module ar_window
        .include "ar.inc"
        .globl  _ar_result, _ar_top_again, _ar_main, _ar_tr
        .globl  _ar_windows, _ar_texts, _ar_window, _ar_menus_win, _ar_back, _ar_timers, _ar_quit, _ar_last_top

        .area   _CODE
_AR_CloseWindow::
        call    window
        push    hl
        xor     a, a                    ; (no V_QUITA_SOLO)
        SIS     SIS_V_QUITA
        call    _ar_top_again
        pop     de
        call    _ar_result
        or      a, a
        ret     NZ
        ld      d, a
        ld      hl, #_ar_windows
        add     hl, de
        add     hl, de
        ld      (hl), a
        inc     hl
        ld      (hl), a
        ld      hl, #_ar_menus_win
        ld      a, (hl)
        cp      a, e
        jr      NZ, 1$
        ld      (hl), #0
1$:
        ld      hl, #_ar_main
        ld      a, (hl)
        cp      a, e
        jr      NZ, 4$
        ld      (hl), #0xFF
4$:
        xor     a, a                    ; (la de arriba, otra vez: su línea de
        ld      (_ar_last_top), a       ; estado, en run.s)
        ld      hl, (_ar_timers)        ; sus AR_Every, fuera
        ld      a, h
        or      a, l
        ld      a, e
        call    NZ, 5$
        ld      a, (_ar_window)         ; sigue la de la función, o la de arriba
        call    _ar_back
        ld      hl, #_ar_windows        ; ninguna: se acaba el programa
        ld      b, #2 * WINDOWS
        xor     a, a
2$:
        or      a, (hl)
        inc     hl
        djnz    2$
        or      a, a
        jr      NZ, 3$
        ld      (_ar_main), a
        ld      hl, #_ar_quit
        or      a, (hl)
        jr      NZ, 3$
        ld      (hl), #2                ; (si luego se abre otra, no)
3$:
        ld      l, #0
        ret
5$:
        jp      (hl)

_AR_RedrawWindow::
        ld      hl, #2                  ; (aquí, 0 es todo)
        add     hl, sp
        ld      l, (hl)
        ld      h, #0
_ar_redraw_window::                     ; HL = la ventana
        SIS     SIS_V_REDIBUJA
        jp      _ar_result

_AR_SetTitle::
        ld      hl, #3
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ex      de, hl
        ld      a, #TR_TEXT
        call    _ar_tr
        ex      de, hl
        call    window
        SIS     SIS_V_TITULO
        jp      _ar_result

_AR_SetStatus::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      a, #TR_TEXT
        call    _ar_tr
        ex      de, hl                  ; se apunta: run.s la pone en cada dibujo
        ld      a, (_ar_window)
        ld      c, a
        ld      b, #0
        ld      hl, #_ar_texts
        add     hl, bc
        add     hl, bc
        ld      (hl), e
        inc     hl
        ld      (hl), d
        push    de
        SIS     SIS_V_ACTIVA
        pop     de
        ld      a, (_ar_window)
        cp      a, l
        ex      de, hl
        jr      NZ, 1$                  ; (no es la de arriba: cuando lo sea)
        SIS     SIS_V_ESTADO
        jp      _ar_result
1$:
        xor     a, a
        jp      _ar_result

;; El primer parámetro, un número de ventana -> HL
window:
        ld      hl, #4
        add     hl, sp
        ld      l, (hl)
_ar_which::                             ; L (0: la de ahora) -> HL
        ld      h, #0
        ld      a, l
        or      a, a
        ret     NZ
        ld      a, (_ar_window)
        ld      l, a
        ret
