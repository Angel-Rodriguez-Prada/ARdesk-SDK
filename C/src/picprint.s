;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; picprint.s - AR_PrintPicture, AR_PrintWidth: un trozo de un dibujo
;; guardado, a la impresora (IP_GRAFICO: franjas de 8 puntos de alto, una
;; columna por byte, el bit 0 arriba). Cada punto del dibujo, una columna y dos
;; puntos de alto, como en AREDIT y ARcalc (franja_col.asm): así sale con la
;; forma de la pantalla. Los colores, en cuatro tramas.

        .module ar_picprint
        .include "ar.inc"
        .globl  _ar_result, _ar_printing, _ar_printing_on, _ar_print_error

IP_GRAFICO      = 2
IP_ANCHO        = 4
COLUMNS         = 640
LINE            = 512                   ; (1022 puntos, dos por byte)

        .area   _DATA
picture:        .ds     1               ; (en este orden, los parámetros)
x:              .ds     2
y:              .ds     2
width:          .ds     2
height:         .ds     2
margin:         .ds     2
columns:        .ds     2
k:              .ds     1
side:           .ds     1
odd:            .ds     1
line:           .ds     LINE
strip:          .ds     2 + COLUMNS

        .area   _CODE
_AR_PrintWidth::
        ld      a, (_ar_printing_on)
        or      a, a
        ld      a, #E_SERVICIO
        scf
        jr      Z, 1$
        ld      a, #IP_ANCHO
        SIS     SIS_IMP
        ret     NC
1$:
        call    _ar_result
        ld      hl, #0
        ret

;; (dibujo, x, y, ancho, alto, margen)
_AR_PrintPicture::
        call    _ar_printing
        ld      hl, #2
        add     hl, sp
        ld      de, #picture
        ld      bc, #11
        ldir
        call    _AR_PrintWidth
        ld      de, #COLUMNS            ; las columnas que hay...
        or      a, a
        sbc     hl, de
        add     hl, de
        jr      C, 1$
        ex      de, hl
1$:
        ex      de, hl
        ld      hl, (margin)            ; ...y las que hacen falta
        ld      bc, (width)
        add     hl, bc
        or      a, a
        sbc     hl, de
        add     hl, de
        jr      C, 2$
        ex      de, hl
2$:
        ld      (columns), hl
        ld      (strip), hl
        ld      de, (margin)
        or      a, a
        sbc     hl, de
        jr      C, 3$
        jr      Z, 3$
        ld      (width), hl
        jr      next
3$:
        ld      a, #E_MEMORY
        scf
        jp      _ar_result
next:                                   ; ---- una franja: 4 líneas ----
        ld      hl, (height)
        ld      a, h
        or      a, l
        jp      Z, _ar_result
        ld      hl, #strip + 2          ; en blanco
        ld      de, #strip + 3
        ld      bc, (columns)
        dec     bc
        ld      (hl), #0
        ld      a, b
        or      a, c
        jr      Z, 1$
        ldir
1$:
        ld      a, #4                   ; de abajo arriba
2$:
        dec     a
        ld      (k), a
        ld      c, a
        ld      b, #0
        ld      hl, (height)            ; (¿la hay?)
        scf
        sbc     hl, bc
        jr      C, 3$
        ld      hl, (y)
        add     hl, bc
        ex      de, hl
        ld      hl, #line
        ld      a, (picture)
        ld      b, #VR_LEE
        CTL     CTL_VRAM
        jp      C, _ar_result
        call    points
3$:
        ld      a, (k)
        or      a, a
        jr      NZ, 2$
        ld      hl, #strip
        ld      bc, (columns)
        inc     bc
        inc     bc
        ld      a, #IP_GRAFICO
        SIS     SIS_IMP
        jp      C, _ar_print_error
        ld      hl, (y)
        ld      de, #4
        add     hl, de
        ld      (y), hl
        ld      hl, (height)
        or      a, a
        sbc     hl, de
        jr      NC, 4$
        ld      hl, #0
4$:
        ld      (height), hl
        jr      next

;; Una línea del dibujo, en los bits de abajo de las columnas; las de antes, dos
;; más arriba
points:
        xor     a, a
        ld      (odd), a
        ld      hl, (x)
        ld      a, l
        and     a, #1
        ld      (side), a
        srl     h
        rr      l
        ld      de, #line
        add     hl, de
        push    hl
        ld      hl, #strip + 2
        ld      de, (margin)
        add     hl, de
        ex      de, hl
        pop     hl                      ; HL = los puntos, DE = las columnas
        ld      bc, (width)
1$:
        push    bc
        ld      a, (side)
        xor     a, #1
        ld      (side), a
        ld      a, (hl)
        jr      Z, 2$
        rrca                            ; el de la izquierda
        rrca
        rrca
        rrca
        jr      3$
2$:
        inc     hl
3$:
        and     a, #15
        push    hl
        ld      hl, #tones
        ld      c, a
        ld      b, #0
        add     hl, bc
        ld      c, (hl)
        pop     hl
        ld      a, (odd)
        xor     a, #1
        ld      (odd), a
        ld      a, c
        jr      NZ, 4$
        rrca
        rrca
4$:
        and     a, #3
        ld      c, a
        ld      a, (de)
        add     a, a
        add     a, a
        or      a, c
        ld      (de), a
        inc     de
        pop     bc
        dec     bc
        ld      a, b
        or      a, c
        jr      NZ, 1$
        ret

;; Cada color (0 a 15): bits 0 y 1, arriba y abajo en una columna par; 2 y 3,
;; en una impar. Los cuatro primeros, como franja_col.asm
tones:  .db     1, 15, 0, 9             ; gris claro, negro, blanco, gris oscuro
        .db     1, 1, 9, 9              ; amarillo, naranja, rojo, magenta
        .db     13, 13, 1, 9            ; morado, azul, cian, verde
        .db     13, 13, 1, 9            ; verde oscuro, marrón, tostado, gris
