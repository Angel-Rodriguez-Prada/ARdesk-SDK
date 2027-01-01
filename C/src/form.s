;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; form.s - Los controles de una ventana (un formulario del sistema: CTL
;; FORM_*, src/base/lib/controles.inc). Para el programa es una tabla de
;; AR_Control: la primera, AR_FORM (hueco para los dos bytes de delante de un
;; formulario del sistema, y la dirección de aquí, ar_form, por la que llega
;; run.s: sin controles, nada de esto va en el programa), y al final
;; AR_FORM_END. En CT_ACCION está la función del programa: mientras dura una
;; llamada, una rutina de aquí, la suya, que apunta cuál se ha usado.

        .module ar_form
        .include "ar.inc"
        .globl  _ar_result, _AR_event, _ar_can_show, _ar_find, _ar_window, _ar_later

CT_TAM          = 15
CT_VALOR        = 9
CT_ACCION       = 12
CT_FLAGS        = 14
AT_CURSOR       = 4
CTT_CAMPO       = 4
FORM_END        = 255
NONE            = 255

        .area   _DATA
hit:    .ds     1                       ; el control usado (NONE: ninguno)
last:   .ds     2                       ; el formulario del último clic o tecla
saved:  .ds     2 * 16                  ; las funciones del programa

        .area   _CODE
_ar_form::
        jp      form_event
        jp      form_draw

;; ---- Para run.s. HL = el formulario; conservan IX ----
form_draw:
        push    ix
        call    prepare
        call    cursors
        CTL     CTL_FORM_DIBUJA
        pop     ix
        or      a, a
        ret

;; HL = la tabla -> IX = el formulario del sistema: cuántos hay y, la primera
;; vez, el foco (el primer campo)
prepare:
        ld      de, #CT_TAM - 2
        add     hl, de
        push    hl
        pop     ix
        inc     hl
        inc     hl
        ld      bc, #16                 ; B = cuántos; C = los que caben
        ld      de, #CT_TAM
1$:
        ld      a, (hl)
        inc     a                       ; FORM_END
        jr      Z, 2$
        inc     b
        add     hl, de
        dec     c
        jr      NZ, 1$
2$:
        ld      a, 0 (ix)
        ld      0 (ix), b
        or      a, a
        jr      NZ, 6$
        ld      a, b
        or      a, a
        jr      Z, 5$
        push    ix
        pop     hl
        inc     hl
        inc     hl
3$:
        call    usable
        jr      Z, 4$
        add     hl, de
        djnz    3$
5$:
        ld      1 (ix), #NONE
        ret
4$:                                     ; (el número: los que hay - los que
        ld      a, 0 (ix)               ; quedan)
        sub     a, b
        ld      1 (ix), a
        ret
6$:                                     ; el campo del foco, desactivado u
        ld      a, 1 (ix)               ; oculto: sin foco (el sistema le da
        cp      a, 0 (ix)               ; las teclas igual)
        ret     NC
        push    ix
        pop     hl
        inc     hl
        inc     hl
        inc     a
        ld      b, a
        jr      8$
7$:
        add     hl, de
8$:
        djnz    7$
        ld      a, (hl)
        cp      a, #CTT_CAMPO
        ret     NZ
        call    usable
        ret     Z
        jr      5$
usable:                                 ; Z: HL es un campo en el que se puede
        ld      a, (hl)                 ; escribir. Conserva todo, menos A
        cp      a, #CTT_CAMPO
        ret     NZ
        push    hl
        push    bc
        ld      bc, #CT_FLAGS
        add     hl, bc
        ld      a, (hl)
        and     a, #3                   ; (CTF_GRIS, CTF_OCULTO)
        pop     bc
        pop     hl
        ret

;; Las acciones de aquí en los controles (DE = actions) o, otra vez, las del
;; programa. Conservan AF
borrow:
        push    af
        ld      a, 0 (ix)
        or      a, a
        jr      Z, 2$
        ld      b, a
        call    first
        ld      de, #saved
1$:
        ld      a, (hl)                 ; la del programa, a saved...
        ld      (de), a
        inc     hl
        inc     de
        ld      a, (hl)
        ld      (de), a
        inc     de
        push    de
        push    hl
        ld      a, 0 (ix)               ; ...y la de aquí: actions + 4 * cuál
        sub     a, b
        add     a, a
        add     a, a
        ld      e, a
        ld      d, #0
        ld      hl, #actions
        add     hl, de
        ex      de, hl
        pop     hl
        ld      (hl), d
        dec     hl
        ld      (hl), e
        ld      de, #CT_TAM
        add     hl, de
        pop     de
        djnz    1$
2$:
        pop     af
        ret
give_back:
        push    af
        ld      a, 0 (ix)
        or      a, a
        jr      Z, 2$
        ld      b, a
        call    first
        ld      de, #saved
1$:
        ld      a, (de)
        ld      (hl), a
        inc     hl
        inc     de
        ld      a, (de)
        ld      (hl), a
        inc     de
        push    de
        ld      de, #CT_TAM - 1
        add     hl, de
        pop     de
        djnz    1$
2$:
        pop     af
        ret
first:                                  ; HL = la acción del primero
        push    ix
        pop     hl
        ld      de, #2 + CT_ACCION
        add     hl, de
        ret

;; ---- El evento (AR_event). Carry: era suyo; HL = la función (0, no) y en
;; AR_event.value, cuál ----
form_event:
        push    ix
        call    prepare
        ld      a, #NONE
        ld      (hit), a
        call    borrow
        call    event
        call    give_back
        jr      NC, 3$
        ld      hl, #0
        ld      a, (hit)
        inc     a
        jr      Z, 2$
        ld      l, a
        ld      (_AR_event + EVO_VALUE), hl
        dec     l
        add     hl, hl
        ld      de, #saved
        add     hl, de
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
2$:
        scf
3$:
        pop     ix
        ret

event:
        ld      a, (_AR_event)
        cp      a, #EV_CLICK
        jr      Z, click
        cp      a, #EV_KEY
        jr      Z, key
        cp      a, #EV_MENU
        jr      Z, menu
not_mine:
        or      a, a
        ret
click:
        ld      hl, (_AR_event + EVO_SCREEN_X)
        ld      de, (_AR_event + EVO_SCREEN_Y)
        CTL     CTL_FORM_CLIC
        jr      NC, not_mine
        ld      (last), ix
        scf
        ret
key:
        ld      a, (_AR_event + EVO_CODE)
        ;; Las de CTRL y HOME, para el programa (^S...): un campo con el foco
        ;; se queda con todas, aunque no le valgan
        cp      a, #28
        jr      NC, 3$
        cp      a, #8                   ; BS
        jr      Z, 3$
        cp      a, #9                   ; TAB
        jr      Z, 3$
        cp      a, #13                  ; ENTER
        jr      NZ, not_mine
3$:
        call    cursors
        CTL     CTL_FORM_TECLA
        jr      NC, not_mine
        ld      (last), ix
        ld      a, (hit)                ; en un campo: lo escrito
        inc     a
        jr      NZ, mine
        ld      a, (_AR_event + EVO_CODE)
        cp      a, #9                   ; (TAB: solo cambia el foco)
        jr      Z, mine
        ld      a, 1 (ix)
        cp      a, 0 (ix)
        jr      NC, mine                ; (ninguno)
        ld      c, a
        call    first
        ld      de, #-CT_ACCION
        add     hl, de
        ld      de, #CT_TAM
        ld      b, c
        inc     b
        jr      2$
1$:
        add     hl, de
2$:
        djnz    1$
        ld      a, (hl)
        cp      a, #CTT_CAMPO
        jr      NZ, mine
        ld      a, c
        ld      (hit), a
mine:
        scf
        ret
menu:                                   ; una lista desplegada (CTL_ELEGIDO)
        ld      hl, (_AR_event + EVO_VALUE)
        ld      de, #0xFFFE
        or      a, a
        sbc     hl, de
        jr      NZ, not_mine
        ld      hl, (last)              ; (¿de este formulario?)
        push    ix
        pop     de
        sbc     hl, de
        jr      NZ, not_mine
        ld      a, (_AR_event + EVO_CODE)
        CTL     CTL_FORM_ELEGIDO
        scf
        ret

        .macro  ACTION  n
        ld      b, #n
        jr      action
        .endm
actions:
        ACTION  0
        ACTION  1
        ACTION  2
        ACTION  3
        ACTION  4
        ACTION  5
        ACTION  6
        ACTION  7
        ACTION  8
        ACTION  9
        ACTION  10
        ACTION  11
        ACTION  12
        ACTION  13
        ACTION  14
        ACTION  15
action:
        ld      a, b
        ld      (hit), a
        ret

;; El campo que tiene el foco en la ventana de ahora: carry, IX = su control, A
;; = su número y DE = el formulario. NC: ninguno. Cambia IX
_ar_field::
        ld      a, (_ar_window)
        call    _ar_find
        ret     Z
        ld      l, W_FORM (ix)
        ld      h, W_FORM + 1 (ix)
        ld      a, h
        or      a, l
        ret     Z
        push    hl
        call    prepare
        pop     de
        ld      a, 1 (ix)
        cp      a, 0 (ix)
        ret     NC
        inc     a
        push    af
        push    de
        pop     ix
        push    de
        ld      de, #CT_TAM
1$:
        add     ix, de
        dec     a
        jr      NZ, 1$
        pop     de
        pop     bc
        ld      a, (ix)
        cp      a, #CTT_CAMPO
        ld      a, b
        scf
        ret     Z
        ccf
        ret

;; ---- Para el programa. Los controles, desde el 1: su sitio en la tabla ----
_AR_DrawControl::
        call    params
        jr      C, no_control
        call    here
        jr      NZ, later
        CTL     CTL_FORM_UNO
;; Lo que devuelve el sistema al dibujar un control no es un error (en la
;; clásica, puede volver con carry): lo que puede fallar, ya está mirado
drawn:
        pop     ix
        xor     a, a
        jp      _ar_result
later:                                  ; tapada: se verá cuando le toque
        call    _ar_later
        jr      drawn
here:                                   ; Z: se puede dibujar. Conserva A y BC
        ld      b, a
        call    _ar_can_show
        ld      a, b
        ret
no_control:
        pop     ix
        ld      a, #1                   ; AR_ERR_SERVICE
        scf
        jp      _ar_result

_AR_SetFocus::
        call    params
        jr      NC, 1$
        inc     a                       ; (NONE: ninguno)
        jr      NZ, no_control
        dec     a
1$:
        call    here
        jr      Z, 2$
        ld      1 (ix), a
        jr      later
2$:
        CTL     CTL_FORM_FOCO
        jr      drawn

_AR_DisableControl::
        call    params
        jr      C, no_control
        ld      b, a                    ; (el del foco: se queda sin él)
        ld      a, c
        or      a, a
        ld      a, b
        jr      Z, 3$
        cp      a, 1 (ix)
        jr      NZ, 3$
        ld      1 (ix), #NONE
3$:
        call    here
        jr      NZ, 1$
        CTL     CTL_FORM_GRIS
        jr      drawn
1$:
        push    ix                      ; HL = sus CTF_*
        pop     hl
        ld      de, #CT_TAM
        inc     a
        inc     hl
2$:
        add     hl, de
        dec     a
        jr      NZ, 2$
        res     0, (hl)                 ; (CTF_GRIS)
        ld      a, c
        or      a, a
        jr      Z, later
        set     0, (hl)
        jr      later

;; IX = el formulario, A = el segundo parámetro menos 1 (0: NONE), C = el
;; tercero; el IX de antes se queda en la pila. Carry: no hay control A
params:
        pop     de
        push    ix
        push    de
        ld      hl, #6
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        dec     a
        inc     hl
        ld      c, (hl)
        push    af
        push    bc
        ex      de, hl
        call    prepare
        pop     bc
        pop     af
        cp      a, 0 (ix)
        ccf
;; El programa ha podido cambiar el texto de un campo (vaciarlo...): su cursor,
;; no más allá del final, que lo siguiente que se escriba iría a memoria que no
;; es suya. IX = el formulario. Conserva todos los registros
cursors:
        push    af
        push    bc
        push    de
        push    hl
        push    ix
        ld      a, 0 (ix)
        or      a, a
        jr      Z, 5$
        cp      a, #17
        jr      NC, 5$
        ld      b, a
1$:
        ld      a, 2 (ix)
        cp      a, #CTT_CAMPO
        jr      NZ, 4$
        ld      l, 2 + CT_VALOR (ix)
        ld      h, 3 + CT_VALOR (ix)
        push    hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      c, #0                   ; C = lo que mide (63 como mucho)
2$:
        ld      a, (de)
        or      a, a
        jr      Z, 3$
        inc     de
        inc     c
        jr      2$
3$:
        pop     hl
        ld      de, #AT_CURSOR
        add     hl, de
        ld      a, c
        cp      a, (hl)
        jr      NC, 4$
        ld      (hl), c
4$:
        ld      de, #CT_TAM
        add     ix, de
        djnz    1$
5$:
        pop     ix
        pop     hl
        pop     de
        pop     bc
        pop     af
        ret
