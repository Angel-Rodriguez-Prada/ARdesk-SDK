;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; job.s - Lo común de la vista previa, el PDF y el móvil: el trabajo de
;; impresión que deja en un fichero (SIS IMP, IP_VISTA) la función de imprimir
;; del programa, la misma con la que imprime.

        .module ar_job
        .include "ar.inc"
        .globl  _ar_job_n, _ar_job_on, _ar_printing_on, _AR_error

IP_CORTA        = 6
IP_VISTA        = 14
IP_A_COLA       = 15

        .area   _CODE
;; HL = la función -> HL = el número del trabajo. Carry: A = el error
_ar_job::
        ld      a, (_ar_printing_on)    ; (dentro de otro, no)
        ld      c, a
        ld      a, (_ar_job_on)
        or      a, c
        ld      a, #E_SERVICIO
        scf
        ret     NZ
        push    hl
        ld      hl, #0
        ld      (_ar_job_n), hl
        ld      a, #IP_VISTA
        SIS     SIS_IMP
        pop     hl
        ret     C
        ld      a, #1
        ld      (_ar_job_on), a
        xor     a, a
        ld      (_AR_error), a
        call    1$
        xor     a, a
        ld      (_ar_job_on), a
        ld      (_ar_printing_on), a
        ld      hl, (_ar_job_n)
        ld      a, h
        or      a, l
        ret     NZ
        ld      a, #IP_CORTA            ; (cortado, o no ha impreso nada)
        SIS     SIS_IMP
        ld      a, (_AR_error)
        or      a, a
        scf
        ret     NZ
        ld      a, #E_FILE
        ret
1$:
        jp      (hl)

;; Fuera el trabajo HL. Conserva AF
_ar_job_drop::
        push    af
        ld      c, #0
        ld      a, #IP_A_COLA
        SIS     SIS_IMP
        pop     af
        ret

;; La ruta del trabajo HL, en DE (PATH_MAX): ARDESK\COLA\nnn.TMP
_ar_job_path::
        push    hl
        push    de
        SIS     SIS_F_RUTA_ARDESK
        pop     hl
        xor     a, a
        ld      bc, #64
        cpir
        dec     hl
        ex      de, hl
        ld      hl, #folder
        ld      bc, #5
        ldir
        pop     hl
        ld      bc, #100
        call    digit
        ld      bc, #10
        call    digit
        ld      a, l
        add     a, #0x30
        ld      (de), a
        inc     de
        ld      hl, #type
        ld      bc, #5
        ldir
        ret
digit:
        ld      a, #0x2F
1$:
        inc     a
        or      a, a
        sbc     hl, bc
        jr      NC, 1$
        add     hl, bc
        ld      (de), a
        inc     de
        ret
folder: .ascii  "COLA"
        .db     0x5C
type:   .asciz  ".TMP"
