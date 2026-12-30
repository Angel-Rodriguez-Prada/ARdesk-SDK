;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; asksave.s - AR_AskReplace, AR_AskSave: las preguntas al guardar, en el
;; idioma elegido (SIS D_GUARDAR).

        .module ar_asksave
        .include "ar.inc"

        .area   _CODE
_AR_AskReplace::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      c, #0
        SIS     SIS_D_GUARDAR
        ld      l, #0
        ret     C
        or      a, a
        ret     NZ
        inc     l
        ret
_AR_AskSave::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      c, #1
        SIS     SIS_D_GUARDAR
        ld      l, a
        ret     NC
        ld      l, #2                   ; (no se ha podido: como cancelar)
        ret
