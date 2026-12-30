;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_scr.s - AR_TakeScreen, AR_ReturnScreen (solo la HD): la pantalla entera,
;; un rato, del programa (SIS P_TEXTO con A = 4), y otra vez las ventanas
;; (SIS P_ABRE). El sistema repone el escritorio y las ventanas, pero la barra
;; de menús sale vacía, y la de DESK no la puede pintar el programa: se guarda
;; aquí, en un segmento del mapper, y se repone. Sus puntos, por el puerto de
;; la VRAM de la V9990 (cada línea, 512 bytes; las 640 de la pantalla, los 320
;; primeros).

        .module ar_hd_scr
        .include "ar.inc"
        .globl  _ar_result, _AR_screen, _AR_ReadSegment, _AR_WriteSegment

P_VRAM          = 0x60
P_REG           = 0x63
P_SEL           = 0x64
P_STATUS        = 0x65
LINE            = 320
MENU_HEIGHT     = 4                     ; (en AR_screen)
E_MEMORIA       = 2

        .area   _DATA
taken:  .ds     1
segment: .ds    2                       ; (como el de AR_GetSegment)
way:    .ds     1                       ; 0: guardar; 1: reponer
line:   .ds     1
place:  .ds     2                       ; (en el segmento)
buffer: .ds     LINE

        .area   _CODE
_AR_TakeScreen::
        ld      a, (_AR_screen + 3)     ; (la clásica)
        or      a, a
        jr      Z, wrong
        ld      a, (taken)
        or      a, a
        jr      NZ, wrong
        SIS     SIS_MEM_PIDE
        ld      c, #E_MEMORIA
        jr      C, failed
        ld      (segment), a
        ld      a, b
        ld      (segment + 1), a
        xor     a, a
        call    bar
        ld      a, #4
        SIS     SIS_P_TEXTO
        ld      a, #1
        ld      (taken), a
        xor     a, a
        jp      _ar_result
wrong:
        ld      c, #E_SERVICIO
failed:
        ld      a, c
        scf
        jp      _ar_result

_AR_ReturnScreen::
        ld      a, (taken)
        or      a, a
        jr      Z, wrong
        xor     a, a
        ld      (taken), a
        SIS     SIS_P_ABRE
        push    af
        ld      a, #1
        call    bar
        ld      bc, (segment)
        ld      a, c
        SIS     SIS_MEM_DEVUELVE
        pop     af
        jp      _ar_result

;; La barra de menús, al segmento (A = 0) o de él (A = 1)
bar:
        ld      (way), a
        ld      a, (_AR_screen + MENU_HEIGHT)
        ld      (line), a
        ld      hl, #0
        ld      (place), hl
1$:
        ld      a, (way)
        or      a, a
        call    NZ, copy
        call    points
        ld      a, (way)
        or      a, a
        call    Z, copy
        ld      hl, (place)
        ld      de, #LINE
        add     hl, de
        ld      (place), hl
        ld      hl, #line
        dec     (hl)
        jr      NZ, 1$
        ret

;; La línea: del búfer a la VRAM, o al revés. (La última, primero)
points:
        in      a, (P_STATUS)           ; (que acabe la orden de antes)
        rrca
        jr      C, points
        ld      a, (way)
        or      a, a
        ld      a, #0                   ; (escribir: R#0 a R#2)
        jr      NZ, 1$
        ld      a, #3                   ; (leer: R#3 a R#5)
1$:
        di
        out     (P_SEL), a
        xor     a, a
        out     (P_REG), a
        ld      a, (line)
        dec     a
        add     a, a
        out     (P_REG), a
        xor     a, a
        out     (P_REG), a
        ld      hl, #buffer
        ld      bc, #0x4000 + P_VRAM     ; (LINE: 64 y 256)
        ld      a, (way)
        or      a, a
        jr      NZ, 2$
        inir
        inir
        ei
        ret
2$:
        otir
        otir
        ei
        ret

;; El búfer, a su sitio en el segmento, o al revés
copy:
        ld      hl, #LINE
        push    hl
        ld      hl, #buffer
        push    hl
        ld      hl, (place)
        push    hl
        ld      hl, (segment)
        push    hl
        ld      a, (way)
        or      a, a
        jr      NZ, 1$
        call    _AR_WriteSegment
        jr      2$
1$:
        call    _AR_ReadSegment
2$:
        ld      hl, #8
        add     hl, sp
        ld      sp, hl
        ret
