;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fload.s - AR_LoadFile, AR_SaveFile: un fichero entero, de una vez.

        .module ar_fload
        .include "ar.inc"
        .globl  _ar_result, _ar_count

E_FIN           = 6

        .area   _CODE
_AR_LoadFile::
        call    path
        ld      a, #1
        SIS     SIS_F_ABRE
        jp      C, _ar_count
        call    block
        SIS     SIS_F_LEE
        push    af
        SIS     SIS_F_CIERRA
        pop     af
        jp      NC, _ar_count
        cp      a, #E_FIN               ; (un fichero vacío no es un error)
        scf
        jp      NZ, _ar_count
        ld      hl, #0
        or      a, a
        jp      _ar_count

_AR_SaveFile::
        call    path
        SIS     SIS_F_CREA
        jp      C, _ar_result
        call    block
        SIS     SIS_F_ESCRIBE
        jr      NC, 1$
        push    af
        SIS     SIS_F_CIERRA
        pop     af
        jp      _ar_result
1$:
        SIS     SIS_F_CIERRA            ; (al cerrarlo también puede fallar)
        jp      _ar_result

path:                                   ; DE = el primer parámetro
        ld      hl, #4
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ret
block:                                  ; DE = el segundo, HL = el tercero
        ld      hl, #6
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ret
