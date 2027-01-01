;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; pdf.s - AR_PrintToPdf: lo que imprime una función, a un PDF (PDF.ARM:
;; docs/guia-programacion.md, 10). Las rutas, por la pila: el módulo ve las
;; páginas 0 y 3.

        .module ar_pdf
        .include "ar.inc"
        .globl  _ar_result, _ar_job, _ar_job_drop, _ar_job_path

FRAME           = 4 + 2 * PATH_MAX

        .area   _CODE
_AR_PrintToPdf::                        ; (función, ruta) -> el error
        push    ix
        ld      ix, #4
        add     ix, sp
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        call    _ar_job
        jr      C, 9$
        ld      0 (ix), l               ; (el número, en su sitio)
        ld      1 (ix), h
        ld      a, #1
        SIS     SIS_ESPERA
        ld      hl, #-FRAME
        add     hl, sp
        ld      sp, hl
        ex      de, hl
        ld      hl, #4
        add     hl, de
        ex      de, hl                  ; HL = DW, DW; DE = la del trabajo
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        push    hl
        ld      hl, #PATH_MAX
        add     hl, de
        ex      (sp), hl
        pop     bc                      ; BC = la del PDF
        ld      (hl), c
        inc     hl
        ld      (hl), b
        push    bc
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        call    _ar_job_path
        pop     de
        ld      l, 2 (ix)
        ld      h, 3 (ix)
        ld      b, #PATH_MAX - 1
1$:
        ld      a, (hl)
        ld      (de), a
        inc     hl
        inc     de
        or      a, a
        jr      Z, 2$
        djnz    1$
        xor     a, a
        ld      (de), a
2$:
        ld      hl, #name
        ld      c, #20                  ; (MOD_PDF)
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
        pop     af
        or      a, a
        jr      Z, 3$
        ld      a, #E_FILE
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
        xor     a, a
        SIS     SIS_ESPERA
        pop     af
9$:
        pop     ix
        jp      _ar_result
name:   .asciz  "PDF.ARM"
