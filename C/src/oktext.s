;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; oktext.s - «Aceptar» en el idioma elegido -> HL (los textos, los de
;; bt_aceptar: idiomas/comun.txt).

        .module ar_oktext
        .globl  _ar_words

        .area   _CODE
_ar_ok_text::
        ld      hl, #words
        jp      _ar_words
words:  .dw     txt_es, txt_ok, txt_es, txt_eu, txt_ok, txt_ok, txt_ca, txt_ok, txt_ok

txt_es: .asciz  "Aceptar"
txt_eu: .asciz  "Ados"
txt_ca: .asciz  "D'acord"
txt_ok: .asciz  "OK"
