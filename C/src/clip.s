;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; clip.s - El portapapeles: un texto, común a todos los programas.

        .module ar_clip
        .include "ar.inc"
        .globl  _ar_result, _ar_count

        .area   _DATA
copy:   .ds     6                       ; segmento, slot (0: lo que se ve), dónde
                                        ; y cuánto
        .area   _CODE
_AR_ClipboardSize::
        SIS     SIS_C_HAY
        ld      l, c
        ld      h, b
        ret
_AR_SetClipboard::
        call    params
        SIS     SIS_C_PON
        jp      _ar_result
_AR_GetClipboard::
        call    params
        SIS     SIS_C_LEE
        ld      l, c
        ld      h, b
        call    _ar_count
        ex      de, hl                  ; el 0 del final
        ld      hl, (copy + 2)
        add     hl, de
        ld      (hl), #0
        ex      de, hl
        ret
params:
        ld      hl, #0
        ld      (copy), hl
        ld      hl, #4
        add     hl, sp
        ld      de, #copy + 2
        ld      bc, #4
        ldir
        ld      hl, #copy
        ret
