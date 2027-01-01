;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; choose.s - AR_ChooseFile: el selector de ficheros. Los parámetros están en
;; la pila en el mismo orden que en su tabla (DF_*, src/sis.inc).

        .module ar_choose
        .include "ar.inc"
        .globl  _ar_result, _ar_top_again, _ar_draw_window, _AR_screen, _ar_tr

DF_TIPOS        = 0x40

        .area   _DATA
table:  .ds     9                       ; modo, título, ruta, nombre, tipos

        .area   _CODE
_AR_ChooseFile::
        ld      hl, #2
        add     hl, sp
        ld      de, #table
        ld      bc, #9
        ldir
        ld      hl, #table + 1
        ld      a, #TR_WORD
        call    _ar_tr
        ld      hl, (table + 7)
        ld      a, h
        or      a, l
        ld      hl, #table
        jr      Z, 1$
        ld      a, (hl)
        or      a, #DF_TIPOS
        ld      (hl), a
1$:
_ar_choose::                            ; HL = la tabla (DF_*)
        SIS     SIS_D_FICHERO
        call    _ar_top_again
        push    af
        ;; La clásica no guarda lo que tapa el selector: lo vuelve a dibujar
        ;; una ventana en cada evento, y un aviso o un trabajo largo saldrían
        ;; con él aún detrás. Aquí, de una vez (como MARCO_FICHERO, marco.asm)
        ld      a, (_AR_screen + 3)
        or      a, a
        jr      NZ, 2$
        ld      hl, #draw
        SIS     SIS_V_DIBUJO
        SIS     SIS_V_ACTIVA
        SIS     SIS_V_REDIBUJA
        ld      hl, #0
        SIS     SIS_V_DIBUJO
        call    _ar_top_again
2$:
        pop     af
        push    af
        call    _ar_result
        pop     af
        ld      l, #0
        ret     C
        or      a, a
        ret     NZ                      ; (cancelado)
        inc     l
        ret

draw:                                   ; IX = la ventana
        push    ix
        pop     hl
        ld      a, l
        jp      _ar_draw_window
