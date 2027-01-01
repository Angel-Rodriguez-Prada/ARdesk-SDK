;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; trhook.s - _ar_tr: los textos de las tablas del programa (menús, botones,
;; controles...), traducidos en su sitio cuando la librería las va a usar, si
;; el programa ha llamado a AR_LoadTexts (texts.s, que pone _ar_hook). A = qué
;; (TR_*) y HL = dónde. Conserva BC, DE, HL e IX (pero
;; con TR_TEXT, HL = la traducción).

        .module ar_trhook

        .area   _DATA
_ar_hook::      .ds     2               ; (0: sin traducir)

        .area   _CODE
_ar_tr::
        push    hl
        ld      hl, (_ar_hook)
        inc     h
        dec     h
        ex      (sp), hl
        ret     NZ                      ; (a texts.s)
        inc     sp
        inc     sp
        ret
