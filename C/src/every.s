;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; every.s - AR_Every: una función del programa cada cierto tiempo. La llama
;; run.s, por _ar_timers, cuando no hay nada más que atender.

        .module ar_every
        .include "ar.inc"
        .globl  _ar_result, _ar_timers, _ar_window, _ar_main, _ar_back, _ar_call_new

JIFFY           = 0xFC9E
RG9SAV          = 0xFFE8                ; bit 1: 1, 50 por segundo; 0, 60
TIMERS          = 4

        .area   _DATA
timers: .ds     TIMERS * 7              ; DW la función (0: libre), cada cuántas
                                        ; imágenes, la siguiente (JIFFY); DB su
                                        ; ventana: la de quien la puso (b7: su
                                        ; función está en marcha)
        .area   _CODE
_AR_Every::
        push    ix
        ld      hl, #4
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      c, (hl)
        inc     hl
        ld      b, (hl)                 ; DE = las décimas, BC = la función
        call    find                    ; ¿ya está?
        jr      Z, 1$
        push    bc
        ld      bc, #0
        call    find                    ; un hueco
        pop     bc
        jr      Z, 1$
        pop     ix
        ld      a, #2                   ; AR_ERR_MEMORY
        scf
        jp      _ar_result
1$:
        ld      a, d
        or      a, e
        jr      NZ, 2$
        ld      c, a                    ; (0 décimas: quitarla)
        ld      b, a
2$:
        ld      0 (ix), c
        ld      1 (ix), b
        ld      l, e                    ; las imágenes: 5 o 6 por décima
        ld      h, d
        add     hl, hl
        add     hl, hl
        add     hl, de
        ld      a, (RG9SAV)
        bit     1, a
        jr      NZ, 3$
        add     hl, de
3$:
        ld      2 (ix), l
        ld      3 (ix), h
        ld      de, (JIFFY)
        add     hl, de
        ld      4 (ix), l
        ld      5 (ix), h
        ld      a, (_ar_window)
        ld      6 (ix), a
        ld      hl, #run
        ld      (_ar_timers), hl
        pop     ix
        xor     a, a
        jp      _ar_result

find:                                   ; la que tiene la función BC -> Z, IX
        ld      ix, #timers
        ld      h, #TIMERS
1$:
        ld      a, 0 (ix)
        cp      a, c
        jr      NZ, 2$
        ld      a, 1 (ix)
        cp      a, b
        ret     Z
2$:
        push    de
        ld      de, #7
        add     ix, de
        pop     de
        dec     h
        jr      NZ, 1$
        inc     h                       ; (NZ)
        ret

;; A = 0: las que tocan; si no, se ha cerrado la ventana A: las suyas, fuera
run:
        push    ix
        ld      ix, #timers
        ld      b, #TIMERS
        ld      c, a
1$:
        ld      a, 0 (ix)
        or      a, 1 (ix)
        jp      Z, 2$
        ld      a, c
        or      a, a
        jr      Z, 7$
        ld      a, 6 (ix)
        and     a, #0x7F
        cp      a, c
        jr      NZ, 2$
        xor     a, a
        ld      0 (ix), a
        ld      1 (ix), a
        jr      2$
7$:
        bit     7, 6 (ix)               ; (en marcha: ha llamado a AR_Update...)
        jr      NZ, 2$
        ld      l, 4 (ix)
        ld      h, 5 (ix)
        ld      de, (JIFFY)
        or      a, a
        sbc     hl, de                  ; HL = lo que falta (JIFFY da la vuelta:
        jr      Z, 8$                   ; por el signo)
        bit     7, h
        jr      NZ, 8$
        ex      de, hl
        ld      l, 2 (ix)
        ld      h, 3 (ix)
        or      a, a
        sbc     hl, de
        jr      NC, 2$                  ; (falta más de lo que dura: ha pasado
8$:                                     ; tanto tiempo que ha dado la vuelta)
        ld      hl, (JIFFY)
        ld      e, 4 (ix)
        ld      d, 5 (ix)
        or      a, a
        sbc     hl, de
        ex      de, hl                  ; DE = lo que se ha pasado
        ld      l, 2 (ix)
        ld      h, 3 (ix)
        or      a, a
        sbc     hl, de                  ; la siguiente, a su hora; si ya ha
        jr      C, 4$                   ; pasado, desde ahora: no se juntan
        jr      NZ, 5$
4$:
        ld      l, 2 (ix)
        ld      h, 3 (ix)
5$:
        ld      de, (JIFFY)
        add     hl, de
        ld      4 (ix), l
        ld      5 (ix), h
        push    bc
        ld      a, 6 (ix)
        or      a, a
        jr      NZ, 6$
        ld      a, (_ar_main)           ; (puesta antes de abrir la ventana: la
        ld      6 (ix), a               ; principal, desde ahora)
6$:
        set     7, 6 (ix)
        call    _ar_back
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        call    _ar_call_new
        res     7, 6 (ix)
        pop     bc
2$:
        ld      de, #7
        add     ix, de
        dec     b
        jp      NZ, 1$
        pop     ix
        ret
