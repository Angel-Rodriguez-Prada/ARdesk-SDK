;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; window.s - AR_CloseWindow, AR_RedrawWindow, AR_SetTitle, AR_SetStatus.

        .module ar_window
        .include "ar.inc"
        .globl  _ar_result, _ar_top_again

        .area   _CODE
_AR_CloseWindow::
        call    window
        xor     a, a                    ; (no V_QUITA_SOLO)
        SIS     SIS_V_QUITA
        call    _ar_top_again
        jp      _ar_result

_AR_RedrawWindow::
        call    window
        SIS     SIS_V_REDIBUJA
        jp      _ar_result

_AR_SetTitle::
        ld      hl, #3
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        call    window
        SIS     SIS_V_TITULO
        jp      _ar_result

_AR_SetStatus::
        pop     bc
        pop     hl
        push    hl
        push    bc
        SIS     SIS_V_ESTADO
        jp      _ar_result

;; El primer parámetro, un número de ventana -> HL
window:
        ld      hl, #4
        add     hl, sp
        ld      l, (hl)
        ld      h, #0
        ret
