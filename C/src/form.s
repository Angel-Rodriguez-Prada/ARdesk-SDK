;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; form.s - Los controles de una ventana (un formulario del sistema: CTL
;; FORM_*, src/base/lib/controles.inc). Para saber cuál se ha usado, cada
;; control lleva en su acción (CT_ACCION) una rutina de aquí, la suya.

        .module ar_form
        .include "ar.inc"
        .globl  _ar_result

CT_TAM          = 15
CT_VALOR        = 9
CT_ACCION       = 12
AT_CURSOR       = 4
CTT_CAMPO       = 4
NONE            = 255

        .area   _DATA
hit:    .ds     1                       ; el control usado (NONE: ninguno)
last:   .ds     2                       ; el formulario del último clic o tecla

        .area   _CODE
_AR_DrawForm::
        pop     bc
        pop     hl
        push    hl
        push    bc
        push    ix
        push    hl
        pop     ix
        ld      a, (hl)                 ; cada control, su acción
        cp      a, #17
        jr      NC, 2$                  ; (demasiados: el sistema lo dice)
        or      a, a
        jr      Z, 2$
        ld      b, a
        ld      de, #2 + CT_ACCION
        add     hl, de
        ld      de, #actions
1$:
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     de
        inc     de
        inc     de
        inc     de
        push    de
        ld      de, #CT_TAM - 1
        add     hl, de
        pop     de
        djnz    1$
2$:
        call    cursors
        CTL     CTL_FORM_DIBUJA
        pop     ix
        jp      _ar_result

_AR_DrawControl::
        call    params
        jr      C, no_control
        CTL     CTL_FORM_UNO
;; Lo que devuelve el sistema al dibujar un control no es un error (en la
;; clásica, puede volver con carry): lo que puede fallar, ya está mirado
drawn:
        pop     ix
        xor     a, a
        jp      _ar_result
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
        CTL     CTL_FORM_FOCO
        jr      drawn

_AR_DisableControl::
        call    params
        jr      C, no_control
        CTL     CTL_FORM_GRIS
        jr      drawn

;; IX = el formulario, A = el segundo parámetro, C = el tercero; el IX de
;; antes se queda en la pila. Carry: no hay control A
params:
        pop     de
        push    ix
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)
        inc     hl
        push    hl
        ld      h, (hl)
        ld      l, a
        push    hl
        pop     ix
        pop     hl
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      c, (hl)
        push    de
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

_AR_FormEvent::
        push    ix
        ld      hl, #4
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a                    ; HL = el evento
        push    de
        pop     ix                      ; IX = el formulario
        ld      a, #NONE
        ld      (hit), a
        push    hl
        ld      a, 0 (ix)               ; (demasiados: el sistema da un error,
        cp      a, #17                  ; con carry, y no es que fuera suyo)
        jr      NC, not_mine
        ld      a, (hl)
        cp      a, #EV_CLICK
        jr      Z, click
        cp      a, #EV_KEY
        jr      Z, key
        cp      a, #EV_MENU
        jr      Z, menu
not_mine:
        pop     hl
        pop     ix
        ld      l, #NONE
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
        CTL     CTL_FORM_CLIC
        jr      NC, not_mine
        ld      (last), ix
        jr      mine
key:
        inc     hl
        ld      a, (hl)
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
        pop     hl
        push    hl
        inc     hl
        ld      a, (hl)
        cp      a, #9                   ; (TAB: solo cambia el foco)
        jr      Z, mine
        ld      a, 1 (ix)
        cp      a, 0 (ix)
        jr      NC, mine                ; (ninguno)
        ld      c, a
        push    ix
        pop     hl
        inc     hl
        inc     hl
        ld      de, #CT_TAM
        ld      b, a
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
        jr      mine
menu:                                   ; una lista desplegada (CTL_ELEGIDO)
        inc     hl
        ld      c, (hl)
        inc     hl
        ld      a, (hl)
        cp      a, #0xFE
        jr      NZ, not_mine
        inc     hl
        ld      a, (hl)
        inc     a
        jr      NZ, not_mine
        ld      hl, (last)              ; (¿de este formulario?)
        push    ix
        pop     de
        or      a, a
        sbc     hl, de
        jp      NZ, not_mine
        ld      a, c
        CTL     CTL_FORM_ELEGIDO
mine:
        pop     hl
        ld      (hl), #0                ; (el evento, ya atendido)
        pop     ix
        ld      a, (hit)
        ld      l, a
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
