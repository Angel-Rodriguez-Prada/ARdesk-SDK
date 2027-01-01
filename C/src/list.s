;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; list.s - Las listas con columnas (CTL LISTA_*, src/base/lib/lista.inc). Las
;; funciones del programa (los textos y las casillas) son de C: mientras dura
;; la llamada, en la lista están las de aquí, que las llaman con sus parámetros
;; en la pila.

        .module ar_list
        .include "ar.inc"
        .globl  _ar_result, _AR_event, _ar_can_show, _ar_later

LS_N            = 8
LS_PRIMERA      = 10
LS_ELEGIDA      = 12
LS_TEXTO        = 16
LS_CASILLA      = 19
LS_CAMBIA       = 30            ; (de la librería, detrás de lo del sistema:
LS_ABRE         = 32            ; las funciones del programa y otra lista)
LS_TITULO       = 34
LS_MARCA        = 36
LS_OTRA         = 38

        .area   _DATA
text:   .ds     2
check:  .ds     2
first:  .ds     2
chosen: .ds     2

        .area   _CODE
_AR_DrawList::
        call    enter
        call    within
        call    _ar_can_show
        jr      NZ, later
        CTL     CTL_LISTA_DIBUJA
        jr      done

_AR_RefreshList::
        call    enter
        call    within
        call    _ar_can_show
        jr      NZ, later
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
        call    _ar_can_show
        jr      NZ, later
        CTL     CTL_LISTA_FILAS
;; (lo que devuelve el sistema al dibujarla no es un error: en la clásica,
;; puede volver con carry)
done:
        call    leave
        pop     ix
        xor     a, a
        jp      _ar_result
later:                                  ; tapada: se verá cuando le toque
        call    _ar_later
        jr      done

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
borrow:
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

;; ---- Las listas de una ventana (run.s). HL = la primera (0, ninguna).
;; Conservan IX ----
_ar_lists_draw::
        push    ix
1$:
        ld      a, h
        or      a, l
        jr      Z, 2$
        push    hl
        pop     ix
        call    borrow
        call    within
        CTL     CTL_LISTA_DIBUJA
        call    leave
        call    next
        jr      1$
2$:
        pop     ix
        ret

next:                                   ; HL = la siguiente
        ld      l, LS_OTRA (ix)
        ld      h, LS_OTRA + 1 (ix)
        ret

;; El evento, si es de una de ellas. Carry: era suyo; HL = la función (0, no)
_ar_lists_event::
        push    ix
1$:
        ld      a, h
        or      a, l
        jr      Z, 2$                   ; (sin carry)
        push    hl
        pop     ix
        call    one
        jr      C, 2$
        call    next
        jr      1$
2$:
        pop     ix
        ret

one:
        call    borrow
        ld      a, (_AR_event)
        cp      a, #EV_CLICK
        jr      Z, click
        cp      a, #EV_KEY
        jr      Z, key
        cp      a, #EV_FRAME
        jr      NZ, nothing
        CTL     CTL_LISTA_IMAGEN
nothing:
        call    leave
        or      a, a
        ret
click:
        ld      hl, (_AR_event + EVO_SCREEN_X)
        ld      de, (_AR_event + EVO_SCREEN_Y)
        CTL     CTL_LISTA_CLIC
        jr      took
key:
        ld      a, (_AR_event + EVO_CODE)
        CTL     CTL_LISTA_TECLA
        jr      C, took
        ld      a, (_AR_event + EVO_CODE)
        cp      a, #13                  ; ENTER: abrir la elegida, si se abren
        jr      NZ, nothing
        ld      a, LS_ABRE (ix)
        or      a, LS_ABRE + 1 (ix)
        jr      Z, nothing
        ld      l, LS_ELEGIDA (ix)
        ld      h, LS_ELEGIDA + 1 (ix)
        ld      a, h
        and     a, l
        inc     a
        jr      Z, nothing
        ld      b, #2
        scf
took:
        jr      NC, nothing
        call    leave                   ; A = la columna, HL = la fila, B = qué
        ld      (_AR_event + EVO_CODE), a
        ld      (_AR_event + EVO_VALUE), hl
        ld      hl, #0
        ld      a, b
        dec     a
        cp      a, #4
        jr      NC, 1$
        add     a, a                    ; (LS_CAMBIA, LS_ABRE, LS_TITULO,
        add     a, #LS_CAMBIA           ; LS_MARCA)
        ld      e, a
        ld      d, #0
        push    ix
        pop     hl
        add     hl, de
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
1$:
        scf
        ret
