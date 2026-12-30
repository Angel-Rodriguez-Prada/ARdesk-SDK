;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; switch.s - AR_SetSwitch: los interruptores de las opciones de un menú. Son
;; las rutinas que mira el sistema al abrirlo (LD A,estado / RET), y tienen que
;; estar en las páginas 0 o 1: por eso van en crt0.s (_ar_switches).

        .module ar_switch
        .globl  _ar_switches

        .area   _CODE
_AR_SetSwitch::
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)                 ; cuál
        inc     hl
        ld      c, (hl)                 ; el estado
        ld      a, e
        cp      a, #16
        ret     NC
        ld      d, #0
        ld      hl, #_ar_switches + 1
        add     hl, de
        add     hl, de
        add     hl, de
        ld      (hl), c
        ret
