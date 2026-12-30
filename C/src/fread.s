;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fread.s - AR_ReadFile, AR_WriteFile: los bytes leídos o escritos (0 con un
;; error: AR_error).

        .module ar_fread
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_ReadFile::
        call    params
        SIS     SIS_F_LEE
        jr      _ar_count
_AR_WriteFile::
        call    params
        SIS     SIS_F_ESCRIBE
_ar_count::                             ; (carry: 0; si no, HL)
        push    hl
        push    af
        call    _ar_result
        pop     af
        pop     hl
        ret     NC
        ld      hl, #0
        ret

;; B = el fichero, DE = el búfer, HL = cuántos
params:
        ld      hl, #4
        add     hl, sp
        ld      b, (hl)
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ret
