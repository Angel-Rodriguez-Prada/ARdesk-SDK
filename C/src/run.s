;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; run.s - AR_Run, AR_Update, AR_Working, AR_Redraw, AR_Quit: el bucle de
;; eventos y su reparto a las funciones del programa (las de su AR_Window).
;; Todas son void f(void): lo que ha pasado está en AR_event, y así da igual
;; cómo pase los parámetros cada SDCC. Una función se llama siempre al volver
;; del sistema, nunca desde dentro de él.

        .module ar_run
        .include "ar.inc"
        .globl  _AR_screen, _ar_result, _ar_inside, _AR_OpenWindow, _AR_CloseWindow
        .globl  _ar_menus, _ar_menus_win, _ar_redraw_window
        .globl  _ar_tabs_draw, _ar_tabs_event, _ar_lists_draw, _ar_lists_event

CORNER          = 16

        .area   _DATA
_AR_event::     .ds     EVO_SIZE
_AR_inside::    .ds     8               ; x, y, ancho, alto
_ar_windows::   .ds     2 * WINDOWS     ; la AR_Window de cada una (desde la 0)
_ar_texts::     .ds     2 * WINDOWS     ; su línea de estado
_ar_window::    .ds     1               ; la de ahora: la de la función
_ar_covered::   .ds     1               ; 1: tiene otra encima, y lo que dibujara
                                        ; su función saldría en la otra: no se hace
_ar_into::      .ds     1               ; el dibujo guardado en el que se dibuja,
                                        ; más 1; 0: en la ventana
_ar_main::      .ds     1               ; la primera (0FFh: cerrada, y quedan otras)
_ar_quit::      .ds     1               ; 1: AR_Quit; 2: cerradas todas
_ar_depth::     .ds     1               ; las funciones del programa en marcha
_ar_joined::    .ds     1               ; 1: esta función ya ha guardado algo para
                                        ; deshacer (undo.s)
_ar_timers::    .ds     2               ; (every.s, si el programa lo usa)
_ar_waiting::   .ds     1               ; (waitkey.s: 1, a la espera; 2, ya la
                                        ; hay)
_ar_key::       .ds     1               ; (la tecla)
stop:           .ds     1               ; un trabajo largo, cortado
drawing:        .ds     1
framing:        .ds     1               ; las funciones de cada imagen, en marcha
_ar_last_top::  .ds     1               ; la de arriba en la imagen anterior (0:
                                        ; se ha cerrado una)
order:          .ds     21              ; el fondo: uno o dos DO_RECT y DO_FIN

        .area   _CODE
_AR_Run::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      a, h
        or      a, l
        jr      Z, 1$                   ; (0: las que ya hay abiertas)
        push    hl
        call    _AR_OpenWindow
        ld      a, l
        pop     hl
        or      a, a
        jr      NZ, 1$
        ld      a, (_AR_error)
        ld      l, a
        ret
4$:                                     ; ninguna abierta: no acabaría nunca
        ld      a, #E_SERVICIO
        scf
        jp      _ar_result
1$:
        ld      hl, (_ar_main)          ; (y _ar_quit)
        ld      a, h
        or      a, l
        jr      Z, 4$
        push    ix
2$:
        ld      a, (_ar_quit)
        or      a, a
        jr      NZ, 3$
        SIS     SIS_EV_SIGUIENTE
        call    fill
        call    deal
        jr      2$
3$:
        pop     ix
        xor     a, a
        jp      _ar_result

        .globl  _AR_error

;; En un bucle del programa: lo que haya pasado, sin esperar. 0: acabar
_AR_Update::
        ld      a, (drawing)            ; (en una función draw, nada: 0)
        or      a, a
        jp      NZ, flag_not
        ld      (_ar_joined), a
        push    ix
        call    to_window
        push    af
        ld      hl, (_ar_window)
        push    hl
        ld      a, (_ar_depth)          ; (en el bucle del programa, lo cortado
        or      a, a                    ; con AR_Working ya ha acabado)
        jr      NZ, 1$
        ld      (stop), a
1$:
        ld      a, (_ar_quit)
        or      a, a
        jr      NZ, 9$
        SIS     SIS_EV_MIRA
        or      a, a
        jr      Z, 2$
        cp      a, #EV_FRAME
        jr      Z, 2$
        call    fill
        call    deal
        ld      a, (_ar_waiting)        ; (AR_WaitKey ya tiene su tecla: lo
        cp      a, #2                   ; demás, para la siguiente)
        jr      NZ, 1$
        jr      9$
2$:
        ld      a, (0xFC9E)             ; (JIFFY: una vez por imagen, la función
        ld      hl, #last_frame         ; de cada imagen)
        cp      a, (hl)
        jr      Z, 3$
        ld      (hl), a
        ld      a, #EV_FRAME
        ld      (_AR_event), a
        call    deal
3$:
        SIS     SIS_V_ACTIVA            ; un menú abierto, o arrastrando algo:
        or      a, a                    ; hasta que acabe (lo que se dibujara
        jr      Z, 9$                   ; saldría encima, y al cerrarlo se iría)
        halt
        jr      1$
9$:
        pop     hl
        ld      a, l
        call    _ar_back
        pop     af
        call    to_picture
        pop     ix
        ld      a, (_ar_quit)
        jr      flag_not
        .area   _DATA
last_frame:     .ds     1
        .area   _CODE

;; En un trabajo largo: solo se dibuja lo que haga falta y se mira si hay que
;; cortarlo (ESC, el cuadro de cierre). 0: cortar. AR_event no cambia
_AR_Working::
        ld      a, (drawing)
        or      a, a
        jr      NZ, 1$
        call    to_window
        push    af
        call    working
        pop     af
        call    to_picture
1$:
        ld      a, (_ar_quit)
        ld      hl, #stop
        or      a, (hl)
flag_not:                               ; L = 1 si A es 0; si no, 0
        ld      l, #1
        or      a, a
        ret     Z
        dec     l
        ret
working:
        SIS     SIS_EV_MIRA
        or      a, a
        jr      Z, 9$
        cp      a, #EV_FRAME
        jr      Z, 9$
        cp      a, #EV_DRAW
        jr      Z, 3$
        cp      a, #EV_RETURN
        jr      Z, 4$
        cp      a, #EV_RESIZE
        jr      NZ, 1$
        dec     c                       ; (C = 1: solo movida)
        jr      Z, working
3$:
        ld      a, l
        call    draw_window
        jr      working
4$:
        call    come_back
        jr      working
1$:
        cp      a, #EV_CLOSE
        jr      Z, 2$
        cp      a, #EV_KEY
        jr      NZ, working
        ld      a, c
        cp      a, #27
        jr      NZ, working
2$:
        ld      a, #1
        ld      (stop), a
        jr      working
9$:
        SIS     SIS_V_ACTIVA            ; (un menú abierto: como en AR_Update)
        or      a, a
        jr      Z, 7$
        halt
        jr      working
7$:
        ld      a, (_ar_window)         ; (el usuario puede haber puesto otra
        call    _ar_turn                ; ventana encima)
        jp      _ar_measure

;; Con AR_DrawInto en un dibujo: mientras se atiende al usuario o se dibuja una
;; ventana, se dibuja en ella, no en el dibujo (ni en él lo de otro programa, si
;; este se minimiza: el destino es uno para todos). A = _ar_into, el de antes;
;; con él, to_picture vuelve a ponerlo. Conservan IX
to_window:
        ld      a, (_ar_into)
        or      a, a
        ret     Z
        push    af
        xor     a, a
        ld      (_ar_into), a
        dec     a
        ld      b, #VR_DESTINO
        CTL     CTL_VRAM
        pop     af
        ret
to_picture:
        or      a, a
        ret     Z
        push    af
        dec     a
        ld      b, #VR_DESTINO
        CTL     CTL_VRAM
        pop     bc
        ret     C                       ; (ya no está: en la ventana)
        ld      a, b
        ld      (_ar_into), a
        ret

_AR_Quit::
        ld      a, #1
        ld      (_ar_quit), a
        ret

;; Lo de dentro de la ventana de ahora, otra vez y ya; si tiene otra encima, en
;; su turno, con su recorte
_AR_Redraw::
        ld      a, (_ar_window)
        ld      l, a
        ld      h, #0
        ld      a, (_ar_covered)
        or      a, a
        jp      NZ, _ar_redraw_window
        ld      a, l
        jp      draw_window

;; ---- El evento (A, C, HL, DE) a AR_event ----
fill:
        ld      (_AR_event), a
        ld      b, a
        ld      a, c
        ld      (_AR_event + EVO_CODE), a
        ld      (_AR_event + EVO_VALUE), hl
        ld      (_AR_event + EVO_SCREEN_X), hl
        ld      a, (_AR_screen + 3)     ; la y: E; en la HD, DE
        or      a, a
        jr      NZ, 1$
        ld      d, a
1$:
        ld      (_AR_event + EVO_SCREEN_Y), de
        ld      a, b
        cp      a, #EV_FRAME
        ret     Z
        cp      a, #EV_DRAW
        ret     Z
        cp      a, #EV_RESIZE
        ret     Z
        SIS     SIS_V_ACTIVA            ; la de arriba (en la clásica, el HL de
        ld      a, l                    ; EV_CLOSE no es la ventana)
        ld      (_AR_event + EVO_WINDOW), a
        ld      (_ar_window), a
        xor     a, a
        ld      (_ar_covered), a
        call    _ar_measure
        ld      a, (_AR_event)
        cp      a, #EV_CLICK
        jr      Z, 2$
        cp      a, #EV_RIGHT_CLICK
        ret     NZ
2$:
        ld      hl, (_AR_event + EVO_SCREEN_X)
        ld      de, (_AR_inside + 0)
        or      a, a
        sbc     hl, de
        ld      (_AR_event + EVO_X), hl
        ld      hl, (_AR_event + EVO_SCREEN_Y)
        ld      de, (_AR_inside + 2)
        or      a, a
        sbc     hl, de
        ld      (_AR_event + EVO_Y), hl
        ret

_ar_measure::                           ; AR_inside
        ld      de, #_AR_inside
        jp      _ar_inside

;; A = una ventana -> IX = su AR_Window; Z: no la hay. Conserva A y BC
_ar_find::
        cp      a, #WINDOWS
        jr      NC, 1$
        ld      e, a
        ld      d, #0
        ld      hl, #_ar_windows
        add     hl, de
        add     hl, de
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        push    de
        pop     ix
        ld      l, a
        ld      a, d
        or      a, e
        ld      a, l
        ret
1$:
        cp      a, a
        ret

;; ---- El reparto. Cambia IX ----
deal:
        ld      a, (_AR_event)
        or      a, a
        ret     Z
        cp      a, #EV_FRAME
        jp      Z, frame
        cp      a, #EV_DRAW
        jr      Z, 2$
        cp      a, #EV_RETURN
        jp      Z, come_back
        cp      a, #EV_RESIZE
        jr      NZ, 3$
        ld      a, (_AR_event + EVO_CODE)       ; (1: solo movida, y ya copiada)
        dec     a
        ret     Z
2$:
        ld      a, (_AR_event + EVO_VALUE)
        jp      draw_window
3$:
        ld      a, (_ar_window)
        call    _ar_find
        ret     Z
        ld      a, (_AR_event)
        sub     a, #EV_CLICK            ; un clic de los dos, fuera de lo de
        cp      a, #2                   ; dentro (el derecho llega de toda la
        jr      NC, 5$                  ; pantalla): no es para el programa
        ld      hl, (_AR_event + EVO_X)
        ld      de, (_AR_inside + 4)
        or      a, a
        sbc     hl, de
        ret     NC
        ld      hl, (_AR_event + EVO_Y)
        ld      de, (_AR_inside + 6)
        or      a, a
        sbc     hl, de
        ret     NC
5$:
        ld      a, (_AR_event)
        cp      a, #EV_BUTTON
        jr      Z, chosen
        cp      a, #EV_CLOSE
        jp      Z, close
        cp      a, #EV_SCROLL
        ld      bc, #W_SCROLL
        jp      Z, call_field
        cp      a, #EV_RIGHT_CLICK
        ld      bc, #W_RIGHT
        jp      Z, call_field
        cp      a, #EV_CLICK
        jr      Z, 4$
        cp      a, #EV_KEY
        jr      Z, 4$
        cp      a, #EV_MENU
        ret     NZ
4$:                                     ; lo de los controles
        ld      l, W_TABS (ix)
        ld      h, W_TABS + 1 (ix)
        call    _ar_tabs_event
        jr      C, call_hl
        ld      l, W_FORM (ix)
        ld      h, W_FORM + 1 (ix)
        xor     a, a
        call    form
        jr      C, call_hl
        ld      l, W_LIST (ix)
        ld      h, W_LIST + 1 (ix)
        call    _ar_lists_event
        jr      C, call_hl
        ld      a, (_AR_event)
        cp      a, #EV_KEY
        jr      Z, key
        ld      bc, #W_CLICK
        cp      a, #EV_CLICK
        jr      Z, call_field
        ld      hl, (_AR_event + EVO_VALUE)     ; (de un menú que no es del
        inc     h                       ; programa: una lista desplegada)
        ret     Z
chosen:
        ld      hl, (_AR_event + EVO_VALUE)
        jr      call_hl
key:
        call    shortcut
        jr      C, call_hl
        ld      l, W_KEY (ix)
        ld      h, W_KEY + 1 (ix)
        ld      a, h
        or      a, l
        jr      NZ, call_hl
        ld      hl, #_ar_waiting        ; (AR_WaitKey)
        ld      a, (hl)
        dec     a
        jr      NZ, 1$
        ld      (hl), #2
        ld      a, (_AR_event + EVO_CODE)
        ld      (_ar_key), a
        ret
1$:
        ld      a, (_AR_event + EVO_CODE)
        cp      a, #27                  ; sin función de teclas: ESC, cerrar
        ret     NZ
close:                                  ; el cuadro de cierre
        ld      l, W_CLOSE (ix)
        ld      h, W_CLOSE + 1 (ix)
        ld      a, h
        or      a, l
        jr      NZ, call_hl
        ld      a, (_ar_window)
        ld      hl, #_ar_main
        cp      a, (hl)
        jp      Z, _AR_Quit
        ld      l, a
        push    hl
        call    _AR_CloseWindow
        pop     hl
        ret

;; La función que hay en IX + BC
call_field:
        push    ix
        pop     hl
        add     hl, bc
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
;; La función HL del programa (0: ninguna)
call_hl:
        ld      a, h
        or      a, l
        ret     Z
;; (HL: una función que empieza: lo cortado era de la de antes. Si va dentro de
;; otra, lo de esa, al volver)
_ar_call_new::
        ld      a, (stop)
        push    af
        xor     a, a
        ld      (stop), a
        call    _ar_call
        pop     bc
        ld      a, (_ar_depth)
        or      a, a
        ret     Z
        ld      a, b
        ld      (stop), a
        ret
_ar_call::
        ld      a, (_ar_depth)
        inc     a
        ld      (_ar_depth), a
        xor     a, a
        ld      (_ar_joined), a
        call    1$
        ld      hl, #_ar_depth
        dec     (hl)
        xor     a, a
        ld      (_ar_joined), a
        ret
1$:
        jp      (hl)

;; Los formularios: lo suyo (form.s) solo está en el programa si los usa: la
;; dirección la da AR_FORM, en CT_TEXTO del primero. HL = el formulario (0,
;; ninguno), A = 0 el evento, 3 dibujarlo
form:
        ld      e, a
        ld      a, h
        or      a, l
        ret     Z                       ; (sin carry)
        ld      a, e
        push    hl
        ld      de, #7
        add     hl, de
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      l, a
        ld      h, #0
        add     hl, de
        pop     de
        ex      de, hl
        push    de
        ret

;; ---- El programa vuelve de estar minimizado (EV_RETURN). A uno de ventana, el
;; sistema le ha puesto todo como estaba. Uno que se queda la pantalla
;; (AR_FULLSCREEN) ha perdido sus dibujos guardados: la función restore de cada
;; ventana, que los hace otra vez, y toda la pantalla. Conserva IX
come_back:
        ld      a, (SIS_RELOJ)
        or      a, a
        ret     NZ
        push    ix
        ld      hl, (_ar_window)        ; (en AR_Working, la función sigue luego:
        push    hl                      ; lo suyo, como estaba)
        ld      a, (_ar_joined)
        push    af
        xor     a, a
        ld      (_ar_into), a           ; (ya no hay dibujo en el que dibujar)
        ld      (_ar_last_top), a
        dec     a
        ld      b, #VR_DESTINO
        CTL     CTL_VRAM
        ld      a, #1
1$:
        push    af
        call    _ar_find
        jr      Z, 2$
        ld      l, W_RESTORE (ix)
        ld      h, W_RESTORE + 1 (ix)
        ld      a, h
        or      a, l
        jr      Z, 2$
        pop     af
        push    af
        push    hl
        call    _ar_turn
        call    _ar_measure
        pop     hl
        call    _ar_call
2$:
        pop     af
        inc     a
        cp      a, #WINDOWS
        jr      NZ, 1$
        ld      hl, #0
        SIS     SIS_V_REDIBUJA
        pop     af
        ld      (_ar_joined), a
        pop     hl
        ld      (_ar_window), hl
        pop     ix
        ret

;; ---- Una imagen: la barra pulsada de una lista, AR_Every y las funciones de
;; cada imagen, de todas las ventanas ----
frame:
        SIS     SIS_V_ACTIVA
        ld      a, l
        call    _ar_turn
        call    _ar_measure
        ld      a, (_ar_window)
        ld      hl, #_ar_last_top
        cp      a, (hl)
        jr      Z, 5$
        ld      (hl), a                 ; (ha pasado arriba: su línea de estado,
        ld      hl, #0                  ; entera. Antes, vacía: el sistema solo
        SIS     SIS_V_ESTADO            ; pone lo que cambia, y al dibujarla puede
        ld      a, (_ar_window)         ; haberla recortado)
        call    _ar_show_text
5$:
        ld      a, (_ar_window)
        call    _ar_find
        jr      Z, 1$
        ld      l, W_LIST (ix)
        ld      h, W_LIST + 1 (ix)
        call    _ar_lists_event
        call    C, call_hl
1$:
        SIS     SIS_V_ACTIVA            ; un menú abierto, o arrastrando algo: lo
        or      a, a                    ; que se dibujara saldría encima
        ret     NZ
        ld      hl, (_ar_timers)
        ld      a, h
        or      a, l
        ld      a, #0                   ; (0: los que tocan)
        call    NZ, 4$
        ld      a, (framing)            ; (una de ellas ha llamado a AR_Update...)
        or      a, a
        ret     NZ
        inc     a
        ld      (framing), a
2$:
        push    af
        call    _ar_find
        jr      Z, 3$
        ld      a, W_FRAME (ix)
        or      a, W_FRAME + 1 (ix)
        jr      Z, 3$
        pop     af
        push    af
        call    _ar_turn
        ld      bc, #W_FRAME
        call    call_field
3$:
        pop     af
        inc     a
        cp      a, #WINDOWS
        jr      NZ, 2$
        xor     a, a
        ld      (framing), a
        ret
4$:
        jp      (hl)

;; Z: se puede dibujar. NZ: no, con carry y A = AR_ERR_SERVICE. Conserva BC,
;; DE y HL
_ar_can_draw::
        ld      a, (_ar_into)
        or      a, a
        jr      Z, _ar_can_show
        cp      a, a
        ret
_ar_can_show::                          ; (lo que va siempre a la ventana)
        ld      a, (_ar_covered)
        or      a, a
        ret     Z
        scf
        ret

;; La ventana de ahora, tapada, ha cambiado: que se dibuje cuando le toque.
;; Conserva IX
_ar_later::
        ld      a, (_ar_window)
        ld      l, a
        ld      h, #0
        SIS     SIS_V_REDIBUJA
        ret

;; Otra vez el turno de la ventana A, si sigue abierta; si no, de la de arriba
_ar_back::
        push    ix
        call    _ar_find
        pop     ix
        jr      NZ, 1$
        SIS     SIS_V_ACTIVA
        ld      a, l
1$:
        call    _ar_turn
        jp      _ar_measure

;; El turno de la ventana A, sin que haya pasado nada en ella
_ar_turn::
        ld      (_ar_window), a
        SIS     SIS_V_ACTIVA
        ld      a, (_ar_window)
        sub     a, l
        jr      Z, 1$
        ld      a, #1
1$:
        ld      (_ar_covered), a
        ret

;; ---- Los atajos: ^X en el texto de la derecha de una opción de los menús de
;; la ventana. Carry: HL = su función ----
shortcut:
        ld      a, (_ar_menus_win)
        ld      hl, #_ar_window
        cp      a, (hl)
        jr      NZ, 9$
        ld      a, (_AR_event + EVO_CODE)
        ld      c, a
        dec     a
        cp      a, #26
        jr      NC, 9$
        ld      hl, (_ar_menus)
1$:                                     ; un menú: DW título, opciones
        ld      a, (hl)
        inc     hl
        or      a, (hl)
        jr      Z, 9$
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        push    hl
        ex      de, hl
2$:                                     ; una opción: DW texto, tecla, función,
        ld      a, (hl)                 ; condición
        inc     hl
        ld      b, (hl)
        inc     hl
        or      a, b
        jr      Z, 5$
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, b                    ; (una raya, o una lista: no)
        or      a, a
        jr      Z, 4$
        ld      a, d
        or      a, e
        jr      Z, 4$
        ld      a, (de)
        cp      a, #0x5E                ; '^'
        jr      NZ, 4$
        inc     de
        ld      a, (de)
        and     a, #31
        cp      a, c
        jr      Z, 6$
4$:
        inc     hl
        inc     hl
        inc     hl
        inc     hl
        jr      2$
5$:
        pop     hl
        jr      1$
6$:                                     ; esta: ¿se puede?
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        pop     bc
        or      a, h
        jr      Z, 7$
        inc     hl                      ; (AR_SWITCH: LD A,estado / RET)
        bit     0, (hl)
        ld      hl, #0                  ; (no: la tecla se queda en nada)
        scf
        ret     Z
7$:
        ex      de, hl
        scf
        ret
9$:
        or      a, a
        ret

;; ---- Dibujar lo de dentro de la ventana A: el fondo, la función del
;; programa y los controles, encima (en ella se les puede cambiar el sitio) ----
_ar_draw_window::
draw_window:
        ld      hl, #drawing            ; (AR_Redraw desde su propia función)
        ld      e, a
        ld      a, (hl)
        or      a, a
        ret     NZ
        ld      a, e
        push    ix
        call    _ar_find
        jp      Z, 9$
        ld      hl, #drawing
        ld      (hl), #1
        ld      hl, (_ar_window)        ; (y _ar_covered)
        push    hl
        ld      l, a
        ld      h, #0
        ld      (_ar_window), hl
        call    _ar_measure
        call    to_window
        push    af
        ld      a, W_BACKGROUND (ix)
        inc     a
        jr      Z, 2$                   ; (AR_NO_BACKGROUND)
        dec     a
        jr      NZ, 1$
        ld      a, #16                  ; AR_C_WINDOW
1$:
        ld      (order + 1), a
        ld      (order + 11), a
        ld      a, #DO_RECT
        ld      (order), a
        ld      hl, #0
        ld      (order + 4), hl
        ld      hl, #-4                 ; desde 4 antes: en la clásica quedan
        ld      (order + 2), hl         ; hasta 3 puntos entre el marco y la x 0
        ld      (order + 12), hl        ; (inside.s); lo de fuera se recorta
        ld      hl, (_AR_inside + 4)
        ld      bc, #4
        add     hl, bc
        ld      (order + 6), hl
        ld      bc, #-CORNER
        add     hl, bc
        ld      (order + 16), hl
        ld      hl, (_AR_inside + 6)
        ld      (order + 8), hl
        ld      a, W_PARTS (ix)         ; con el cuadro de tamaño y sin barras,
        and     a, #0x2C                ; el cuadro está dentro, abajo a la
        cp      a, #0x20                ; derecha: esa esquina no se rellena
        ld      a, #0
        jr      NZ, 3$
        ld      a, (_AR_screen + 3)     ; (en la clásica, 11 líneas de alto)
        or      a, a
        jr      NZ, 4$
        ld      c, #-11
4$:
        add     hl, bc
        ld      (order + 8), hl
        ld      (order + 14), hl
        xor     a, a
        sub     a, c
        ld      l, a
        ld      h, #0
        ld      (order + 18), hl
        ld      a, #DO_RECT
3$:
        ld      (order + 10), a
        ld      hl, #order
        CTL     CTL_DIBUJA
2$:
        ld      l, W_DRAW (ix)
        ld      h, W_DRAW + 1 (ix)
        ld      a, h
        or      a, l
        call    NZ, 8$
        ld      l, W_TABS (ix)
        ld      h, W_TABS + 1 (ix)
        call    _ar_tabs_draw
        ld      l, W_LIST (ix)
        ld      h, W_LIST + 1 (ix)
        call    _ar_lists_draw
        ld      l, W_FORM (ix)
        ld      h, W_FORM + 1 (ix)
        ld      a, #3
        call    form
        SIS     SIS_V_ACTIVA            ; la línea de estado: la de arriba
        ld      a, (_ar_window)
        cp      a, l
        call    Z, _ar_show_text
        pop     af
        call    to_picture
        pop     hl
        ld      (_ar_window), hl
        xor     a, a
        ld      (drawing), a
9$:
        pop     ix
        ret
8$:
        jp      (hl)

;; La línea de estado de la ventana A, si tiene
_ar_show_text::
        or      a, a
        ret     Z
        ld      e, a
        ld      d, #0
        ld      hl, #_ar_texts
        add     hl, de
        add     hl, de
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        or      a, h
        ret     Z
        SIS     SIS_V_ESTADO
        ret
