;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_font.s - AR_LoadFont, AR_LoadFontFile, AR_DrawFont, AR_FontWidth (solo
;; la HD): las letras de un fichero .LHD (CTL LETRAS y DO_LETRAS). El sistema
;; las pinta con el avance que se le dé para cada una, y el fichero no lo
;; trae: aquí se mide al cargarlas (los puntos de su dibujo y los de
;; separación); las de ancho fijo de ARdesk, el suyo.
;;
;; El .LHD (tools/fuente_hd.py): "DLHD", versión, cuántos juegos y, en 16, 8
;; bytes por juego: DB filas (18), bytes por fila (1 o 2), log2 de lo que
;; ocupa cada letra (32 bytes o 64), el primer código (32), cuántos, - / DW
;; dónde empiezan sus dibujos. Los títulos (WEBGRAN.LHD) son de 28 filas: el
;; juego 0, las 14 de arriba; el 1, las 14 de abajo. Cada mitad se pinta como
;; una letra de 18 (las 4 últimas, vacías): hacen falta 32 libres.

        .module ar_hd_font
        .include "ar.inc"
        .globl  _ar_result, _ar_draw, _ar_hd_only, _AR_screen

FN_NUMBER       = 0                     ; AR_Font: DB el número del sistema
FN_SECOND       = 1                     ; DB el de la mitad de abajo (255: no)
FN_HEIGHT       = 2                     ; DB filas
FN_BOLD         = 3                     ; DB lo que cada letra ocupa de más en
FN_WIDTHS       = 4                     ; negrita / DS CODES: los avances

FIRST           = 32
CODES           = 160
ROWS            = 18
HALF            = 14
LETTERS         = 120                   ; (DO_LT_MAX)
BUFFER          = 128
TITLE           = 8                     ; (AR_FONT_TITLE)
WIDE            = 4

        .area   _DATA
font:   .ds     2
path:   .ds     2
set:    .ds     1
gap:    .ds     1                       ; los puntos de separación
file:   .ds     1
bytes:  .ds     1                       ; por fila
left:   .ds     1
dest:   .ds     2
buffer: .ds     BUFFER
folder: .ds     64 + 13
text:   .ds     2
total:  .ds     2
more:   .ds     1                       ; (negrita)
order:  .ds     9 + 2 * LETTERS + 1     ; DO_LETRAS / DB juego, tinta, estilo /
                                        ; DW x, y / DB cuántas / letra, avance
        .area   _CODE
_AR_LoadFontFile::                      ; (letra, fichero, juego)
        call    _ar_hd_only
        ld      hl, #2
        add     hl, sp
        ld      de, #font
        ld      bc, #5
        ldir
        call    clear
        call    load
        jp      C, failed
        ld      (hl), a
        ld      a, #1
        call    measure
        jr      done

_AR_LoadFont::                          ; (letra, cuál: AR_FONT_*)
        call    _ar_hd_only
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        ld      (font), de
        ld      (set), a
        call    clear
        cp      a, #TITLE + 1           ; (clear conserva A)
        ccf
        ld      a, #E_SERVICIO
        jp      C, failed
        ld      de, #folder
        ld      (path), de
        SIS     SIS_F_RUTA_ARDESK
        jp      C, failed
        ld      hl, #folder - 1         ; y detrás, el nombre
1$:
        inc     hl
        ld      a, (hl)
        or      a, a
        jr      NZ, 1$
        ex      de, hl
        ld      hl, #n_text
        ld      a, (set)
        cp      a, #TITLE
        jr      NZ, 2$
        ld      hl, #n_title
2$:
        ld      bc, #12
        ldir
        jp      Z, title
        call    load
        jp      C, failed
        ld      (hl), a
        ld      a, (set)                ; las de ancho fijo: el suyo
        ld      c, a
        ld      b, #0
        ld      hl, #fixed
        add     hl, bc
        ld      a, (hl)
        or      a, a
        jr      Z, 4$
        ld      hl, (font)
        ld      bc, #FN_BOLD
        add     hl, bc
        ld      (hl), b                 ; (en negrita, lo mismo)
        ld      b, #CODES
3$:
        inc     hl
        ld      (hl), a
        djnz    3$
        xor     a, a
        jp      _ar_result
4$:
        ld      a, c                    ; a doble ancho, 2 de separación
        cp      a, #WIDE
        ld      a, #1
        jr      NZ, 5$
        inc     a
5$:
        call    measure
done:
        jp      C, failed
        ld      hl, (font)              ; el espacio
        ld      bc, #FN_WIDTHS
        add     hl, bc
        ld      a, (hl)
        or      a, a
        jr      NZ, 1$
        ld      a, (bytes)
        add     a, a
        add     a, a
        ld      (hl), a
1$:
        xor     a, a
        jp      _ar_result
failed:                                 ; (carry, A = el error)
        ld      hl, (font)
        ld      (hl), #0xFF
        inc     hl
        inc     hl
        ld      (hl), #0                ; (FN_HEIGHT)
        jp      _ar_result

title:
        xor     a, a
        ld      (set), a
        call    load
        jp      C, failed
        ld      (hl), a
        ld      a, #1
        call    measure
        jp      C, failed
        ld      a, #1
        ld      (set), a
        call    load
        jp      C, failed
        inc     hl                      ; FN_SECOND
        ld      (hl), a
        inc     hl
        ld      (hl), #HALF + ROWS
        inc     hl
        inc     hl
        ld      (hl), #6                ; (el espacio: vez y media el de 4)
        ld      a, #1
        call    measure
        jr      done

fixed:  .db     0, 6, 5, 4, 0, 12, 10, 8
n_text: .asciz  "AREDIT.LHD"
        .db     0
n_title: .asciz "WEBGRAN.LHD"

;; La letra (font), vacía. Conserva A
clear:
        ld      hl, (font)
        ld      (hl), #0xFF
        inc     hl
        ld      (hl), #0xFF
        inc     hl
        ld      (hl), #ROWS
        inc     hl
        ld      (hl), #1
        ld      b, #CODES
1$:
        inc     hl
        ld      (hl), #0
        djnz    1$
        ret

;; El juego (set) de (path), al sistema -> A = su número, HL = la letra
load:
        ld      hl, (path)
        ld      a, (set)
        CTL     CTL_LETRAS
        ld      hl, (font)
        ret

;; Los avances del juego (set) de (path): A, los puntos de separación. Se
;; queda el mayor de lo que haya (los títulos, en dos mitades)
measure:
        ld      (gap), a
        ld      de, (path)
        ld      a, #1                   ; (solo leer)
        SIS     SIS_F_ABRE
        ret     C
        ld      a, b
        ld      (file), a
        call    1$
        push    af
        ld      a, (file)
        ld      b, a
        SIS     SIS_F_CIERRA
        pop     af
        ret
1$:
        ld      a, (set)                ; su entrada
        add     a, a
        add     a, a
        add     a, a
        add     a, #16
        ld      l, a
        ld      h, #0
        call    seek
        ret     C
        ld      hl, #8
        call    read
        ret     C
        ld      a, (buffer + 1)
        ld      (bytes), a
        ld      a, (buffer + 4)
        or      a, a
        ret     Z
        cp      a, #CODES + 1
        jr      C, 2$
        ld      a, #CODES
2$:
        ld      (left), a
        ld      hl, (font)
        ld      de, #FN_WIDTHS
        add     hl, de
        ld      (dest), hl
        ld      hl, (buffer + 6)
        call    seek
        ret     C
3$:
        ld      hl, #BUFFER             ; (4 letras, o 2)
        call    read
        ret     C
        ld      hl, #buffer
4$:
        call    width
        push    hl
        ld      hl, (dest)
        or      a, a
        jr      Z, 5$
        ld      c, a
        ld      a, (gap)
        add     a, c
        cp      a, (hl)
        jr      C, 5$
        ld      (hl), a
5$:
        inc     hl
        ld      (dest), hl
        ld      hl, #left
        dec     (hl)
        pop     hl
        jr      Z, 6$
        push    hl
        ld      de, #buffer + BUFFER
        or      a, a
        sbc     hl, de
        pop     hl
        jr      NZ, 4$
        jr      3$
6$:
        xor     a, a
        ret

seek:                                   ; el fichero, al byte HL
        ld      de, #0
        ld      a, (file)
        ld      b, a
        xor     a, a
        SIS     SIS_F_POSICION
        ret
read:                                   ; HL bytes, al búfer
        ld      a, (file)
        ld      b, a
        ld      de, #buffer
        SIS     SIS_F_LEE
        ret

;; HL = un dibujo -> A = hasta qué punto llega (0: vacío), HL = el siguiente
width:
        ld      de, #0                  ; todas las filas, juntas
        ld      b, #ROWS
1$:
        ld      a, (hl)
        inc     hl
        or      a, d
        ld      d, a
        ld      a, (bytes)
        dec     a
        jr      Z, 2$
        ld      a, (hl)
        inc     hl
        or      a, e
        ld      e, a
2$:
        djnz    1$
        ld      a, (bytes)
        dec     a
        ld      c, #32 - ROWS
        jr      Z, 3$
        ld      c, #64 - 2 * ROWS
3$:
        add     hl, bc
        ld      a, e
        or      a, a
        ld      c, #16
        jr      NZ, 4$
        ld      a, d
        or      a, a
        ret     Z
        ld      c, #8
4$:
        rrca
        jr      C, 5$
        dec     c
        jr      4$
5$:
        ld      a, c
        ret

;; El avance de la letra A (0: no la tiene). Conserva BC, DE y HL
advance:
        push    hl
        push    bc
        sub     a, #FIRST
        jr      C, 1$
        cp      a, #CODES
        jr      NC, 1$
        ld      c, a
        ld      b, #0
        ld      hl, (font)
        add     hl, bc
        ld      c, #FN_WIDTHS
        add     hl, bc
        ld      a, (hl)
        or      a, a
        jr      Z, 2$
        ld      hl, #more
        add     a, (hl)
        jr      2$
1$:
        xor     a, a
2$:
        pop     bc
        pop     hl
        ret
;; A = el estilo: lo que crece cada letra, a (more)
bold:
        and     a, #1
        jr      Z, 1$
        ld      hl, (font)
        ld      de, #FN_BOLD
        add     hl, de
        ld      a, (hl)
1$:
        ld      (more), a
        ret

_AR_FontWidth::                         ; (letra, texto, estilo)
        ld      a, (_AR_screen + 3)     ; (la clásica: 0, con el error)
        or      a, a
        jr      NZ, 3$
        ld      a, #E_SERVICIO
        scf
        call    _ar_result
        ld      hl, #0
        ret
3$:
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      (font), de
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        push    de
        call    bold
        pop     hl
        ld      de, #0
1$:
        ld      a, (hl)
        inc     hl
        or      a, a
        jr      Z, 2$
        call    advance
        add     a, e
        ld      e, a
        jr      NC, 1$
        inc     d
        jr      1$
2$:
        ex      de, hl
        ret

_AR_DrawFont::                          ; (letra, x, y, texto, tinta, estilo)
        call    _ar_hd_only
        ld      hl, #2
        add     hl, sp
        ld      de, #font
        ldi
        ldi
        ld      de, #order + 4
        ld      bc, #4
        ldir
        ld      de, #text
        ldi
        ldi
        ld      de, #order + 2
        ldi
        ld      a, (hl)
        ld      (de), a
        call    bold
        ld      hl, (font)              ; una letra sin cargar (a ceros): no
        inc     hl
        ld      a, (hl)                 ; FN_SECOND
        inc     hl
        inc     (hl)                    ; FN_HEIGHT
        dec     (hl)
        ld      c, #E_SERVICIO
        jr      Z, 6$
        inc     a                       ; un título que empieza por encima: nada
        jr      Z, 1$                   ; (si no, saldría su mitad de abajo)
        ld      a, (order + 7)
        rlca
        ld      c, #0
        jr      NC, 1$
6$:
        ld      a, c
        cp      a, #1                   ; (carry: 0, bien)
        ccf
        jp      _ar_result
1$:
        ld      hl, (text)              ; las que empiezan a la izquierda, fuera:
7$:                                     ; con una, el sistema no pinta ninguna
        ld      a, (order + 5)
        rlca
        jr      NC, 8$
        ld      a, (hl)
        or      a, a
        jr      Z, 8$
        inc     hl
        call    advance
        push    hl
        ld      hl, (order + 4)
        ld      c, a
        ld      b, #0
        add     hl, bc
        ld      (order + 4), hl
        pop     hl
        jr      7$
8$:
        ld      de, #order + 9          ; hasta LETTERS letras
        ld      bc, #0                  ; B, cuántas
        ld      (total), bc
2$:
        ld      a, (hl)
        or      a, a
        jr      Z, 3$
        inc     hl
        ld      (de), a
        inc     de
        call    advance
        ld      (de), a
        inc     de
        push    hl
        ld      hl, #total
        add     a, (hl)
        ld      (hl), a
        jr      NC, 4$
        inc     hl
        inc     (hl)
4$:
        pop     hl
        inc     b
        ld      a, b
        cp      a, #LETTERS
        jr      NZ, 2$
3$:
        ld      (text), hl
        xor     a, a
        ld      (de), a                 ; DO_FIN
        ld      a, b
        ld      (order + 8), a
        ld      hl, (font)
        ld      a, (hl)                 ; FN_NUMBER
        inc     hl
        ld      c, (hl)                 ; FN_SECOND
        push    bc
        ld      hl, #order
        ld      (hl), #DO_LETRAS
        ld      (order + 1), a
        inc     c                       ; un título en cursiva: la mitad de
        jr      Z, 9$                   ; arriba, 3 más allá (cada una se inclina
        ld      a, (order + 3)          ; por su cuenta: así siguen)
        and     a, #2
        jr      Z, 9$
        ld      hl, (order + 4)
        push    hl
        inc     hl
        inc     hl
        inc     hl
        ld      (order + 4), hl
        ld      hl, #order
        call    _ar_draw
        ex      de, hl
        pop     hl
        ld      (order + 4), hl
        ex      de, hl
        jr      10$
9$:
        call    _ar_draw
10$:
        pop     bc
        ld      a, l
        or      a, a
        ret     NZ
        ld      a, c                    ; la mitad de abajo
        inc     a
        jr      Z, 5$
        ld      a, c
        ld      (order + 1), a
        ld      hl, (order + 6)
        push    hl
        ld      de, #HALF
        add     hl, de
        ld      (order + 6), hl
        ld      hl, #order
        call    _ar_draw
        ex      (sp), hl
        ld      (order + 6), hl
        pop     hl
        ld      a, l
        or      a, a
        ret     NZ
5$:
        ld      hl, (order + 4)
        ld      de, (total)
        add     hl, de
        ld      (order + 4), hl
        ld      hl, (text)
        ld      a, (hl)
        or      a, a
        jp      NZ, 1$
        ld      l, a
        ret
