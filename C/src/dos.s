;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; dos.s - Lo que el sistema no da y se pide al MSX-DOS 2 (DOS2-FCS.TXT, 3.36,
;; 3.38, 3.48, 3.87 y 3.88; los errores, DOS2-PIS.TXT, 5). Un error de disco
;; vuelve como un error: las rutinas de ARdesk ya están puestas.

        .module ar_dos
        .include "ar.inc"
        .globl  _ar_result, _ar_dos_result

        .area   _CODE
;; (ruta) -> el error
_AR_MakeFolder::
        pop     bc
        pop     de
        push    de
        push    bc
        push    ix
        push    iy
        ld      bc, #0x9044             ; _CREATE: una carpeta (10h), y nueva (80h)
        xor     a, a
        call    BDOS
        pop     iy
        pop     ix
        jp      _ar_dos_result

;; (AR_Time *)
_AR_GetTime::
        pop     bc
        pop     hl
        push    hl
        push    bc
        push    ix
        push    iy
1$:
        push    hl
        ld      c, #0x2A                ; _GDATE
        call    BDOS
        ld      c, l                    ; BC = el año, DE = mes y día
        ld      b, h
        pop     hl
        push    hl
        ld      (hl), c
        inc     hl
        ld      (hl), b
        inc     hl
        ld      (hl), d
        inc     hl
        ld      (hl), e
        inc     hl
        ld      (hl), a                 ; el día de la semana (0, domingo)
        inc     hl
        push    hl
        push    de
        ld      c, #0x2C                ; _GTIME
        call    BDOS
        ld      c, l
        ld      b, h
        ld      a, d
        pop     de
        pop     hl
        ld      (hl), b
        inc     hl
        ld      (hl), c
        inc     hl
        ld      (hl), a
        push    de                      ; (si entre las dos ha pasado la
        ld      c, #0x2A                ; medianoche, otra vez)
        call    BDOS
        pop     bc
        ld      a, e
        cp      a, c
        pop     hl
        jr      NZ, 1$
        pop     iy
        pop     ix
        ret

;; (programa, fichero o 0) -> el error: ARDESK_SIGUE = "PROGRAMA FICHERO"
_AR_OpenNext::
        push    ix
        push    iy
        ld      ix, #6
        add     ix, sp
        ld      hl, #-PATH_MAX
        add     hl, sp
        ld      sp, hl
        ex      de, hl                  ; DE = el valor, en la pila
        push    de
        ld      b, #PATH_MAX - 1
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        call    put
        jr      C, 2$
        ld      l, 2 (ix)
        ld      h, 3 (ix)
        ld      a, h
        or      a, l
        jr      Z, 1$
        ld      a, (hl)
        or      a, a
        jr      Z, 1$
        ld      a, b
        or      a, a
        jr      Z, 2$
        ld      a, #0x20
        ld      (de), a
        inc     de
        dec     b
        jr      Z, 2$
        call    put
        jr      C, 2$
1$:
        xor     a, a
        ld      (de), a
        pop     de
        ld      hl, #variable
        ld      c, #0x6C                ; _SENV
        call    BDOS
3$:
        ld      hl, #PATH_MAX
        add     hl, sp
        ld      sp, hl
        pop     iy
        pop     ix
        jp      _ar_dos_result
2$:
        pop     de
        ld      a, #0xD8                ; .PLONG
        jr      3$
put:                                    ; HL a DE; B = las que caben. Carry: no
        ld      a, (hl)
        or      a, a
        ret     Z
        ld      (de), a
        inc     hl
        inc     de
        djnz    put
        ld      a, (hl)
        or      a, a
        ret     Z
        scf
        ret
variable:
        .asciz  "ARDESK_SIGUE"

;; (búfer) -> el error: la carpeta del programa, de la variable PROGRAM
_AR_GetProgramFolder::
        pop     bc
        pop     de
        push    de
        push    bc
_ar_folder::                            ; DE = 64 bytes
        push    ix
        push    iy
        push    de
        xor     a, a
        ld      (de), a
        ld      hl, #program
        ld      bc, #(64 * 256) + 0x6B  ; _GENV
        call    BDOS
        pop     hl
        pop     iy
        pop     ix
        ld      e, l                    ; hasta la última \ o :
        ld      d, h
1$:
        ld      a, (hl)
        inc     hl
        or      a, a
        jr      Z, 3$
        cp      a, #0x5C
        jr      Z, 2$
        cp      a, #0x3A
        jr      NZ, 1$
2$:
        ld      e, l
        ld      d, h
        jr      1$
3$:
        ld      (de), a
        jp      _ar_result
program:
        .asciz  "PROGRAM"
