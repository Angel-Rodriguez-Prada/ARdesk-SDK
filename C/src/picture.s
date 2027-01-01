;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; picture.s - Los dibujos guardados (los trozos de CTL VRAM): pedirlos,
;; pintar en ellos, cargarlos de un fichero, sus puntos y rellenar.

        .module ar_picture
        .include "ar.inc"
        .globl  _ar_result, _ar_into

        .macro  VRAM    f
        ld      b, #f
        CTL     CTL_VRAM
        .endm

        .area   _ATEXIT                 ; (el destino es uno para todos los
        call    window                  ; programas)

        .area   _CODE
window:
        ld      a, #0xFF
        VRAM    VR_DESTINO
        ret
_AR_NewPicture::                        ; (ancho, alto) -> el dibujo, o 255
        pop     bc
        pop     hl
        pop     de
        push    de
        push    hl
        push    bc
        VRAM    VR_PIDE
        ld      l, a
        jr      NC, number
failed:                                 ; (carry: el error en A)
        call    _ar_result
        ld      l, #0xFF
        ret

_AR_GetPoint::                          ; (dibujo, x, y) -> el color, o 255
        call    params
        VRAM    VR_PUNTO
        ld      l, a
        jr      C, failed
number:                                 ; (sin error: L)
        push    hl
        xor     a, a
        call    _ar_result
        pop     hl
        ret

_AR_FreePicture::
        call    params
        ld      hl, #_ar_into           ; (si se dibujaba en él: a la ventana)
        inc     a
        cp      a, (hl)
        jr      NZ, 1$
        ld      (hl), #0
1$:
        dec     a
        VRAM    VR_SUELTA
        jp      _ar_result
_AR_DrawInto::
        call    params
        push    af
        VRAM    VR_DESTINO
        pop     bc
        jp      C, _ar_result
        inc     b                       ; (AR_THE_WINDOW: 0)
        ld      a, b
        ld      (_ar_into), a
        xor     a, a
        jp      _ar_result
_AR_LoadPicture::                       ; (dibujo, ruta)
        call    params
        VRAM    VR_FICHERO
        jp      _ar_result

_AR_WritePoints::                       ; (dibujo, línea, puntos)
        call    params
        ex      de, hl
        VRAM    VR_ESCRIBE
        jp      _ar_result
_AR_ReadPoints::
        call    params
        ex      de, hl
        VRAM    VR_LEE
        jp      _ar_result

_AR_Paint::                             ; (dibujo, x, y, color, borde): los
        ld      hl, #2                  ; datos de VR_PINTA, en la pila
        add     hl, sp
        ld      a, (hl)
        inc     hl
        VRAM    VR_PINTA
        jp      _ar_result

_AR_PictureSize::                       ; (ruta, &ancho, &alto)
        pop     bc
        pop     hl
        push    hl
        push    bc
        VRAM    VR_MIDE
        jp      C, _ar_result
        push    de                      ; el alto
        push    hl                      ; el ancho
        ld      hl, #8
        add     hl, sp
        pop     bc
        call    store
        pop     bc
        call    store
        xor     a, a
        jp      _ar_result
store:                                  ; BC, en la dirección que hay en (HL)
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, c
        ld      (de), a
        inc     de
        ld      a, b
        ld      (de), a
        ret

;; Los parámetros de quien llama: A = el primero (un byte), HL y DE = los dos
;; siguientes
params:
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      c, (hl)
        inc     hl
        ld      b, (hl)
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      h, b
        ld      l, c
        ret
