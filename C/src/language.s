;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; language.s - AR_GetLanguage, y elegir un texto con ella (_ar_words).

        .module ar_language
        .include "ar.inc"

        .area   _CODE
_AR_GetLanguage::
        SIS     SIS_I_IDIOMA
        ld      l, a
        ret

;; HL = 9 textos (DW: uno por idioma, en el orden de los .IDI) -> HL = el del
;; elegido (uno que no se conoce: en inglés)
_ar_words::
        SIS     SIS_I_IDIOMA
        cp      a, #9
        jr      C, 1$
        ld      a, #1
1$:
        ld      c, a
        ld      b, #0
        add     hl, bc
        add     hl, bc
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ret
