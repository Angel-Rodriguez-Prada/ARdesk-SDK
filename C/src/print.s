;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; print.s - Imprimir (SIS IMP), por la cola del sistema y en la impresora
;; elegida por el usuario. Una línea lleva delante su formato y un 1 (acaba el
;; párrafo) y detrás un 0 (src/base/imp_msx.asm, LINEA).

        .module ar_print
        .include "ar.inc"
        .globl  _ar_result, _ar_dos_result

LINE_MAX        = 200
IP_ABRE         = 0
IP_LINEA        = 1
IP_PAGINA       = 3
IP_CIERRA       = 5
IP_CORTA        = 6

        .area   _DATA
_ar_job_n::     .ds     2               ; (job.s: el trabajo, si no iba a la cola)
_ar_job_on::    .ds     1               ; (job.s: 1, el siguiente es para él; 2, ya
                                        ; lo tiene, y no se abre otro)
_ar_printing_on:: .ds   1               ; 1: hay un trabajo abierto
line:   .ds     2 + 1 + LINE_MAX + 1

        .area   _ATEXIT                 ; (el sistema solo admite uno: si se
        call    leave                   ; quedara abierto, nadie podría imprimir)

        .area   _CODE
_AR_PrintOpen::
        ld      a, (_ar_job_on)
        cp      a, #2
        jr      Z, no_job
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      de, #0                  ; (los tabuladores de siempre)
        xor     a, a                    ; IP_ABRE
        SIS     SIS_IMP
        jp      C, _ar_print_error
        ld      a, #1
        ld      (_ar_printing_on), a
        xor     a, a
        jp      _ar_result

;; Vuelve si hay un trabajo abierto; si no, a quien ha llamado a la función, con
;; el error. Cambia A y HL
_ar_printing::
        ld      a, (_ar_printing_on)
        or      a, a
        ret     NZ
        pop     hl
no_job:
        ld      a, #E_SERVICIO
        scf
        jp      _ar_result
_AR_PrintLine::
        call    _ar_printing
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
        and     a, #7                   ; (el estilo de lo de antes sigue: aquí
        or      a, #0x10                ; cambia, con su marca, imp_msx.asm)
        ld      (hl), a
        inc     hl
        ld      bc, #(LINE_MAX * 256) + 4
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
        call    _ar_printing
        ld      a, #IP_PAGINA
        jr      print
_AR_PrintClose::
        call    _ar_printing
        xor     a, a
        ld      (_ar_printing_on), a
        ld      a, #IP_CIERRA
        SIS     SIS_IMP
        jr      C, _ar_print_error
        ld      (_ar_job_n), hl
        ld      hl, #_ar_job_on
        ld      a, (hl)
        or      a, a
        jp      Z, _ar_result
done:
        ld      (hl), #2
        xor     a, a
        jp      _ar_result
_AR_PrintCancel::
        ld      a, (_ar_printing_on)
        or      a, a
        jp      Z, _ar_result
        call    leave
        ld      hl, #_ar_job_on
        ld      a, (hl)
        or      a, a
        jp      Z, _ar_result
        jr      done
leave:
        ld      a, (_ar_printing_on)
        ld      hl, #_ar_job_on
        or      a, (hl)
        ret     Z
        xor     a, a
        ld      (_ar_printing_on), a
        ld      a, #IP_CORTA
        SIS     SIS_IMP
        ret
print:
        SIS     SIS_IMP
        jp      NC, _ar_result
_ar_print_error::
        bit     7, a                    ; (el disco, lleno...: el error del DOS)
        jp      NZ, _ar_dos_result
        or      a, a                    ; (cortado: el error puede venir a 0)
        scf
        jp      NZ, _ar_result
        ld      a, #E_FILE
        scf
        jp      _ar_result
