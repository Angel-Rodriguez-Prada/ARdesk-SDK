;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; crt0.s - El arranque de un programa de ARdesk en C. Va el primero al
;; enlazar (0100h). Mira que esté el sistema, prepara las variables, abre la
;; pantalla, la mide y llama a main(); al volver, a ARdesk. La pila es la que
;; pone el sistema, en la página 3.

        .module crt0
        .include "ar.inc"
        .globl  _main
        .globl  _AR_info, _AR_icon      ; (la cabecera: la del programa o, si
                                        ; no la pone, la de la librería)
        .globl  _AR_screen
        .globl  s__DATA, s__HEAP, l__HEAP
        .globl  s__INITIALIZER, l__INITIALIZER, s__INITIALIZED

SIS_BLOQUE      = 0xC010        ; "SIS" y la versión de la interfaz
SIS_SEG         = 0xC0FE
AR_INTERFACE    = 8             ; (la que hace falta: ARdesk 2.0)

        .area   _CODE
start:
        ld      hl, #SIS_BLOQUE
        ld      a, (hl)
        cp      a, #0x53                ; 'S'
        jr      NZ, no_system
        inc     hl
        ld      a, (hl)
        cp      a, #0x49                ; 'I'
        jr      NZ, no_system
        inc     hl
        ld      a, (hl)
        cp      a, #0x53
        jr      NZ, no_system
        inc     hl
        ld      a, (hl)
        cp      a, #AR_INTERFACE
        jr      C, no_system
        ld      a, (SIS_SEG)
        or      a, a
        jr      Z, no_system
        ;; ¿Cabe? El final, C000h como mucho (desde ahí, el sistema)
        ld      hl, #s__HEAP
        ld      de, #l__HEAP
        add     hl, de
        jr      C, too_big
        ld      de, #0x3FFF             ; (HL > C000h: se pasa de 65535)
        add     hl, de
        jr      C, too_big
        ld      de, #0xC001             ; (HL, el final otra vez) si ha dado la
        add     hl, de                  ; vuelta en 64 KB, antes que las variables
        ld      de, #s__DATA
        or      a, a
        sbc     hl, de
        jr      C, too_big
        call    gsinit
        SIS     SIS_P_ABRE
        ld      de, #_AR_screen
        CTL     CTL_MEDIDAS
        call    at_start                ; (lo de cada parte que lo necesita)
        call    _main
_exit::
_AR_Exit::
        call    at_exit                 ; (cerrar la red, callar el sonido...)
        SIS     SIS_SALIR

too_big:
        SIS     SIS_P_ABRE
        ld      hl, #txt_big
        ld      de, #btn_big
        SIS     SIS_D_AVISO
        SIS     SIS_SALIR

no_system:
        ld      de, #txt_no_system
        ld      c, #0x09                ; _STROUT
        call    BDOS
        ld      bc, #0x0162             ; _TERM, con error
        jp      BDOS

txt_no_system:
        .ascii  "This program needs ARdesk 2.0"
        .db     13, 10, 0x24
txt_big:
        .asciz  "This program is too big."
txt_ok:
        .asciz  "OK"
btn_big:
        .dw     txt_ok, 0

        ;; Los interruptores de los menús (AR_SWITCH, switch.s): 16 rutinas
        ;; LD A,estado / RET. Aquí, porque el sistema las llama con la página 2
        ;; ocupada y esto siempre está en la 0
_ar_switches::
        .db     0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9
        .db     0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9
        .db     0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9
        .db     0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9, 0x3E, 1, 0xC9
        .db     0x3E, 0, 0xC9, 0x3E, 0, 0xC9    ; (16 y 17: AR_Undo, AR_Redo)

        ;; El orden de las zonas para el enlazador
        .area   _HOME
        .area   _INITIALIZER
        .area   _GSINIT
        .area   _GSFINAL
        .area   _ATSTART                ; lo que hay que hacer al empezar, con
        .area   _ATSTARTEND             ; la pantalla ya abierta, y al acabar:
        .area   _ATEXIT                 ; CALL de cada parte de la librería que
        .area   _ATEXITEND              ; esté en el programa

        .area   _DATA
        .area   _INITIALIZED
        .area   _BSEG
        .area   _BSS
        .area   _HEAP

        .area   _GSINIT
gsinit::
        ;; Las variables, a 0 (en el .ARP no van)...
        ld      hl, #s__HEAP
        ld      de, #l__HEAP
        add     hl, de
        ld      de, #s__DATA
        or      a, a
        sbc     hl, de                  ; HL = cuántos bytes
        ld      b, h
        ld      c, l
        ld      h, d
        ld      l, e
        jr      gs_test
gs_zero:
        ld      (hl), #0
        inc     hl
        dec     bc
gs_test:
        ld      a, b
        or      a, c
        jr      NZ, gs_zero
        ;; ...y las que empiezan con un valor, con el suyo
        ld      bc, #l__INITIALIZER
        ld      a, b
        or      a, c
        jr      Z, gs_next
        ld      de, #s__INITIALIZED
        ld      hl, #s__INITIALIZER
        ldir
gs_next:
        ;; (detrás, lo que añada el compilador)
        .area   _GSFINAL
        ret
        .area   _ATSTART
at_start:
        .area   _ATSTARTEND
        ret
        .area   _ATEXIT
at_exit:
        .area   _ATEXITEND
        ret
