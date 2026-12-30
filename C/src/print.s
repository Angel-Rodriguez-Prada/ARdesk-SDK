;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; print.s - Imprimir (SIS IMP), por la cola del sistema y en la impresora
;; elegida por el usuario. Una línea lleva delante su formato y un 1 (acaba el
;; párrafo) y detrás un 0 (src/base/imp_msx.asm, LINEA).

        .module ar_print
        .include "ar.inc"
        .globl  _ar_result

LINE_MAX        = 200
IP_ABRE         = 0
IP_LINEA        = 1
IP_PAGINA       = 3
IP_CIERRA       = 5
IP_CORTA        = 6

        .area   _DATA
line:   .ds     2 + LINE_MAX + 1

        .area   _CODE
_AR_PrintOpen::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      de, #0                  ; (los tabuladores de siempre)
        xor     a, a                    ; IP_ABRE
        jr      print
_AR_PrintLine::
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)                 ; el formato
        ld      hl, #line
        ld      (hl), a
        inc     hl
        ld      (hl), #1
        inc     hl
        ld      bc, #(LINE_MAX * 256) + 3
1$:
        ld      a, (de)
        or      a, a
        jr      Z, 2$
        ld      (hl), a
        inc     hl
        inc     de
        inc     c
        djnz    1$
2$:
        ld      (hl), #0
        ld      b, #0                   ; BC = cuántos, con el 0
        ld      hl, #line
        ld      a, #IP_LINEA
        jr      print
_AR_PrintPage::
        ld      a, #IP_PAGINA
        jr      print
_AR_PrintClose::
        ld      a, #IP_CIERRA
        jr      print
_AR_PrintCancel::
        ld      a, #IP_CORTA
print:
        SIS     SIS_IMP
        jp      NC, _ar_result
        or      a, a                    ; (cortado: el error puede venir a 0)
        scf
        jp      NZ, _ar_result
        ld      a, #3                   ; AR_ERR_FILE
        scf
        jp      _ar_result
