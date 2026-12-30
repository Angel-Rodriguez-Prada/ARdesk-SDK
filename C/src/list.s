;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; list.s - Las listas con columnas (CTL LISTA_*, src/base/lib/lista.inc). Las
;; funciones del programa (los textos y las casillas) son de C: mientras dura
;; la llamada, en la lista están las de aquí, que las llaman con sus parámetros
;; en la pila.

        .module ar_list
        .include "ar.inc"
        .globl  _ar_result

LS_N            = 8
LS_PRIMERA      = 10
LS_ELEGIDA      = 12
LS_TEXTO        = 16
LS_CASILLA      = 19

        .area   _DATA
text:   .ds     2
check:  .ds     2
first:  .ds     2
chosen: .ds     2

        .area   _CODE
_AR_DrawList::
        call    enter
        call    within
        CTL     CTL_LISTA_DIBUJA
        jr      done

_AR_RefreshList::
        call    enter
        call    within
        CTL     CTL_LISTA_FILAS
        jr      done

_AR_SelectRow::
        call    enter
        ld      hl, #6
        add     hl, sp
        ld      a, (hl)
        ld      LS_ELEGIDA (ix), a
        inc     hl
        ld      a, (hl)
        ld      LS_ELEGIDA + 1 (ix), a
        call    within
        CTL     CTL_LISTA_VE
        CTL     CTL_LISTA_FILAS
;; (lo que devuelve el sistema al dibujarla no es un error: en la clásica,
;; puede volver con carry)
done:
        call    leave
        pop     ix
        xor     a, a
        jp      _ar_result

;; Si ahora hay menos filas, la elegida y la primera, dentro de las que hay: el
;; sistema no lo mira. IX = la lista
within:
        ld      l, LS_PRIMERA (ix)
        ld      h, LS_PRIMERA + 1 (ix)
        ld      (first), hl
        ld      l, LS_ELEGIDA (ix)
        ld      h, LS_ELEGIDA + 1 (ix)
        ld      (chosen), hl
        ld      e, LS_N (ix)
        ld      d, LS_N + 1 (ix)
        dec     de                      ; DE = la última (0FFFFh: ninguna)
        ;; La primera que puede ser: con la última elegida, y a la vista
        ld      LS_ELEGIDA (ix), e
        ld      LS_ELEGIDA + 1 (ix), d
        xor     a, a
        ld      LS_PRIMERA (ix), a
        ld      LS_PRIMERA + 1 (ix), a
        ld      a, d
        and     a, e
        inc     a
        ret     Z
        push    de
        CTL     CTL_LISTA_VE
        pop     de
        ld      l, LS_PRIMERA (ix)
        ld      h, LS_PRIMERA + 1 (ix)
        ld      bc, (first)
        or      a, a
        sbc     hl, bc
        jr      C, 1$
        ld      LS_PRIMERA (ix), c
        ld      LS_PRIMERA + 1 (ix), b
1$:
        ld      hl, (chosen)            ; ninguna: sigue así
        ld      a, h
        and     a, l
        inc     a
        jr      Z, 2$
        ex      de, hl
        or      a, a
        sbc     hl, de                  ; (la última - la elegida)
        ret     C                       ; (no la hay: la última)
        ex      de, hl
2$:
        ld      LS_ELEGIDA (ix), l
        ld      LS_ELEGIDA + 1 (ix), h
        ret

;; IX = la lista (el primer parámetro); el IX de antes se queda en la pila
enter:
        pop     de
        push    ix
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        push    hl
        pop     ix
        push    de
        ld      l, LS_TEXTO (ix)
        ld      h, LS_TEXTO + 1 (ix)
        ld      (text), hl
        ld      l, LS_CASILLA (ix)
        ld      h, LS_CASILLA + 1 (ix)
        ld      (check), hl
        ld      hl, #call_text
        ld      LS_TEXTO (ix), l
        ld      LS_TEXTO + 1 (ix), h
        ld      hl, #call_check
        ld      LS_CASILLA (ix), l
        ld      LS_CASILLA + 1 (ix), h
        ret
;; Las del programa, otra vez. Conserva AF, BC y HL
leave:
        ld      de, (text)
        ld      LS_TEXTO (ix), e
        ld      LS_TEXTO + 1 (ix), d
        ld      de, (check)
        ld      LS_CASILLA (ix), e
        ld      LS_CASILLA + 1 (ix), d
        ret

;; HL = la fila, A = la columna -> HL = el texto
call_text:
        push    iy
        push    af
        inc     sp
        push    hl
        ld      hl, (text)
        call    jump
        pop     af
        inc     sp
        pop     iy
        ret
;; HL = la fila, C = 1 cámbiala -> A = 0 o 1
call_check:
        push    iy
        ld      a, c
        push    af
        inc     sp
        push    hl
        ld      hl, (check)
        call    jump
        pop     af
        inc     sp
        pop     iy
        ld      a, l
        ret
jump:
        jp      (hl)

_AR_ListEvent::
        call    enter
        ld      hl, #6
        add     hl, sp
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a                    ; HL = el evento
        push    hl
        ld      a, (hl)
        cp      a, #EV_CLICK
        jr      Z, click
        cp      a, #EV_KEY
        jr      Z, key
        cp      a, #EV_FRAME
        jr      NZ, nothing
        CTL     CTL_LISTA_IMAGEN
nothing:
        call    leave
        pop     hl
        pop     ix
        ld      l, #0
        ret
click:
        ld      de, #EVO_SCREEN_X
        add     hl, de
        ld      c, (hl)
        inc     hl
        ld      b, (hl)
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      h, b
        ld      l, c
        CTL     CTL_LISTA_CLIC
        jr      took
key:
        inc     hl
        ld      a, (hl)
        CTL     CTL_LISTA_TECLA
took:
        jr      NC, nothing
        call    leave                   ; A = la columna, HL = la fila, B = qué
        pop     de
        pop     ix
        ex      de, hl
        ld      (hl), #0                ; (el evento, ya atendido)
        inc     hl
        ld      (hl), a
        inc     hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        ld      l, b
        ret
