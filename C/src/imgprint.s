;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; imgprint.s - AR_PrintImage: la imagen de un fichero, a la impresora, por un
;; dibujo guardado; y su ficha (IP_IMAGEN), con la que el PDF, la vista previa y
;; la impresora Wi-Fi la dan en color, desde el fichero.

        .module ar_imgprint
        .include "ar.inc"
        .globl  _ar_result, _AR_NewPicture, _AR_FreePicture, _AR_LoadPicture
        .globl  _AR_PrintPicture, _AR_error, _ar_printing

IP_IMAGEN       = 16

        .area   _DATA
card:   .ds     6 + 64                  ; DW x, ancho, alto y la ruta

        .area   _CODE
_AR_PrintImage::                        ; (ruta, ancho, alto, margen)
        call    _ar_printing
        push    ix
        ld      ix, #4
        add     ix, sp
        ld      l, 4 (ix)
        ld      h, 5 (ix)
        ld      (card + 4), hl
        push    hl
        ld      l, 2 (ix)
        ld      h, 3 (ix)
        ld      (card + 2), hl
        push    hl
        call    _AR_NewPicture
        pop     af
        pop     af
        ld      c, l
        inc     l
        jr      Z, 9$
        push    bc
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        push    hl
        ld      b, c
        push    bc
        inc     sp
        call    _AR_LoadPicture
        inc     sp
        pop     hl
        pop     bc
        ld      a, l                    ; (el error, en AR_error)
        push    bc
        ld      a, (_AR_error)
        or      a, a
        jr      NZ, 3$
        ld      de, #card + 6           ; la ficha
        ld      b, #63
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
        ld      l, 6 (ix)
        ld      h, 7 (ix)
        ld      (card + 0), hl
        ld      hl, #card
        ld      a, #IP_IMAGEN
        SIS     SIS_IMP                 ; (si no la hay, sin color)
        pop     bc
        push    bc
        ld      hl, (card + 0)
        push    hl
        ld      hl, (card + 4)
        push    hl
        ld      hl, (card + 2)
        push    hl
        ld      hl, #0
        push    hl
        push    hl
        ld      b, c
        push    bc
        inc     sp
        call    _AR_PrintPicture
        ld      hl, #11
        add     hl, sp
        ld      sp, hl
3$:
        pop     bc
        ld      a, (_AR_error)
        push    af
        ld      b, c
        push    bc
        inc     sp
        call    _AR_FreePicture
        inc     sp
        pop     af
        ld      (_AR_error), a
9$:
        pop     ix
        ld      a, (_AR_error)
        ld      l, a
        ret
