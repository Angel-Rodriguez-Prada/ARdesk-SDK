;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; phone.s - AR_PrintToPhone: lo que imprime una función, en PDF, al móvil del
;; usuario (ENVIO.ARM: docs/guia-programacion.md, 10), que da él los avisos.

        .module ar_phone
        .include "ar.inc"
        .globl  _ar_result, _ar_job, _ar_job_drop, _ar_job_path, _ar_top_again

FRAME           = 4 + PATH_MAX

        .area   _CODE
_AR_PrintToPhone::                      ; (función, 1 en papel) -> el error
        push    ix
        ld      ix, #4
        add     ix, sp
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        call    _ar_job
        jr      C, 9$
        ld      0 (ix), l
        ld      1 (ix), h
        ld      hl, #-FRAME
        add     hl, sp
        ld      sp, hl
        ex      de, hl
        ld      hl, #4
        add     hl, de
        ex      de, hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        ld      a, 2 (ix)
        ld      (hl), a
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        call    _ar_job_path
        ld      hl, #name
        ld      c, #21                  ; (MOD_ENVIO)
        SIS     SIS_MOD_CARGA
        jr      C, 3$
        ld      b, a
        push    bc
        ld      hl, #2
        add     hl, sp
        xor     a, a
        SIS     SIS_MOD_LLAMA
        pop     bc
        push    af
        SIS     SIS_MOD_SUELTA
        call    _ar_top_again
        pop     af
        or      a, a
        jr      Z, 3$
        ld      a, #E_HOST
        scf
3$:
        push    af
        pop     bc
        ld      hl, #FRAME
        add     hl, sp
        ld      sp, hl
        push    bc
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        call    _ar_job_drop
        pop     af
9$:
        pop     ix
        jp      _ar_result
name:   .asciz  "ENVIO.ARM"
