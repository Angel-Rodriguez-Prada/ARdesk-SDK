;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; asktext.s - AR_AskText, AR_AskFileName: un aviso con un campo para escribir
;; (SIS D_TEXTO), con «Aceptar» y «Cancelar» en el idioma elegido (bt_cancelar:
;; idiomas/comun.txt).

        .module ar_asktext
        .include "ar.inc"
        .globl  _ar_result, _ar_ok_text, _ar_words, _ar_tr

        .area   _DATA
table:  .ds     8                       ; DT_*: texto, botones, búfer, letras, tipo
buttons:
        .ds     6

        .area   _CODE
_AR_AskFileName::
        ld      hl, #0x010C             ; un nombre: 12 letras (8.3)
        jr      ask
_AR_AskText::
        ld      hl, #6
        add     hl, sp
        ld      l, (hl)
        ld      h, #0                   ; cualquier letra
ask:
        ld      (table + 6), hl
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ex      de, hl
        ld      a, #TR_TEXT
        call    _ar_tr
        ex      de, hl
        ld      (table + 0), de
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      (table + 4), de
        ld      hl, #buttons
        ld      (table + 2), hl
        call    _ar_ok_text
        ld      (buttons + 0), hl
        ld      hl, #words
        call    _ar_words
        ld      (buttons + 2), hl
        ld      hl, #0
        ld      (buttons + 4), hl
        ld      hl, #table
        SIS     SIS_D_TEXTO
        push    af
        call    _ar_result
        pop     af
        ld      l, #0
        ret     C
        or      a, a
        ret     NZ
        inc     l
        ret

words:  .dw     txt_es, txt_en, txt_es, txt_eu, txt_de, txt_nl, txt_ca, txt_fr, txt_es
txt_es: .asciz  "Cancelar"
txt_en: .asciz  "Cancel"
txt_eu: .asciz  "Utzi"
txt_de: .asciz  "Abbruch"
txt_nl: .asciz  "Annuleer"
txt_ca: .ascii  "Anul"                  ; (l·l: FAh en el juego del MSX)
        .db     0xFA
        .asciz  "la"
txt_fr: .asciz  "Annuler"
