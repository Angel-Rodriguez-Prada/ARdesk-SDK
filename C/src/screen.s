;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; screen.s - AR_screen (las medidas: CTL MEDIDAS, las pide crt0.s) y
;; AR_IsHD: más de 255 líneas, la HD.

        .module ar_screen
        .area   _DATA
_AR_screen::
        .ds     14                      ; (MD_TAM)

        .area   _CODE
_AR_IsHD::
        ld      l, #0
        ld      a, (_AR_screen + 3)     ; (el alto, el byte alto)
        or      a, a
        ret     Z
        inc     l
        ret
