;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_sprit.s - AR_DrawSprites, AR_ShowSprites (solo la HD): las figuras que se mueven sobre un
;; fondo (CTL VRAM, VR_FIGURAS). Al volver bien, donde está cada una pasa a ser
;; donde estaba, para la llamada siguiente. El sistema no pinta la que lleva
;; AR_SPRITE_SAME (FG_IGUAL) aunque se haya movido: aquí se le quita a las que
;; no están donde estaban, mientras dura la llamada.

        .module ar_hd_sprit
        .include "ar.inc"
        .globl  _ar_result, _ar_hd_only, _ar_can_show

HEAD            = 6                     ; la cabecera: cuántas, el de trabajo, x, y
SPRITE          = 15                    ; (FG_TAM)
SPRITE_X        = 7                     ; (FG_X; detrás, FG_Y, FG_XA y FG_YA)

SPRITES         = 16                    ; (FG_MAX)

        .area   _DATA
back:   .ds     1
table:  .ds     2
count:  .ds     1                       ; (0 si son demasiadas)
flags:  .ds     SPRITES                 ; (FG_TROZO de cada una)

        .area   _CODE
_AR_ShowSprites::                       ; (fondo, tabla): como si ninguna
        call    _ar_hd_only             ; estuviera ya (FG_XA = FG_NADA)
        call    params
        jr      Z, draw
        ld      de, #SPRITE_X + 4
        add     hl, de
        ld      de, #SPRITE - 1
1$:
        ld      (hl), #0
        inc     hl
        ld      (hl), #0x80
        add     hl, de
        djnz    1$
        jr      draw
_AR_DrawSprites::                       ; (fondo, tabla)
        call    _ar_hd_only
        call    params
draw:
        call    _ar_can_show            ; (tapada por otra ventana: nada)
        jp      NZ, _ar_result
        call    first
        jr      Z, 3$
        ld      de, #flags
1$:
        ld      a, (hl)
        ld      (de), a
        inc     de
        push    hl
        push    de
        push    bc
        call    same
        pop     bc
        pop     de
        pop     hl
        jr      Z, 2$
        res     7, (hl)
2$:
        call    next
        djnz    1$
3$:
        ld      hl, (table)
        ld      a, (back)
        ld      b, #VR_FIGURAS
        CTL     CTL_VRAM
        push    af
        call    first
        jr      Z, 7$
        ld      de, #flags              ; como estaban
4$:
        ld      a, (de)
        ld      (hl), a
        inc     de
        call    next
        djnz    4$
        pop     af
        jp      C, _ar_result
        call    first                   ; y donde están, donde estaban
        ld      de, #SPRITE_X
        add     hl, de
5$:
        push    bc
        ld      d, h
        ld      e, l
        inc     de
        inc     de
        inc     de
        inc     de
        ld      bc, #4
        ldir
        ld      c, #SPRITE - 4
        add     hl, bc
        pop     bc
        djnz    5$
        xor     a, a
        jp      _ar_result
7$:
        pop     af
        jp      _ar_result

;; Los parámetros de quien la llama. Sigue en first
params:
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)
        ld      (back), a
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      (table), hl
        ld      a, (hl)
        cp      a, #SPRITES + 1
        jr      C, 1$
        xor     a, a                    ; (demasiadas: lo dice el sistema)
1$:
        ld      (count), a
first:                                  ; HL = la primera, B = cuántas (Z: 0)
        ld      hl, (table)
        ld      bc, #HEAD
        add     hl, bc
        ld      a, (count)
        ld      b, a
        or      a, a
        ret
next:                                   ; HL = la siguiente
        push    de
        ld      de, #SPRITE
        add     hl, de
        pop     de
        ret
same:                                   ; Z: la figura HL está donde estaba
        ld      de, #SPRITE_X
        add     hl, de
        ld      d, h
        ld      e, l
        inc     de
        inc     de
        inc     de
        inc     de
        ld      b, #4
1$:
        ld      a, (de)
        cp      a, (hl)
        ret     NZ
        inc     hl
        inc     de
        djnz    1$
        ret
