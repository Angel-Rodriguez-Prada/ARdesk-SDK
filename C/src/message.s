;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; message.s - AR_Message: un aviso con «Aceptar» en el idioma elegido.

        .module ar_message
        .globl  _ar_alert, _ar_ok_text, _AR_error

        .area   _DATA
buttons:
        .ds     4                       ; (el texto y un 0)

        .area   _CODE
_AR_Message::
        call    _ar_ok_text
        ld      (buttons), hl
        ld      hl, #0
        ld      (buttons + 2), hl
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      de, #buttons
        call    _ar_alert
        ld      a, (_AR_error)
        ld      l, a
        ret
