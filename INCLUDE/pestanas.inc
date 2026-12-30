; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; lib/pestanas.inc - Las pestañas: su estructura (PS_*) y sus constantes.
; La incluyen lib/pestanas.asm y los programas que las piden al sistema
; (CTL PEST_*: sis.inc; docs/interfaz-pantalla.md, 11)
; ============================================================

; (x e y, desde lo de dentro de la ventana: docs/interfaz-pantalla.md, 11.3)
PS_X        EQU 0           ; DW la tira: x (múltiplo de 4)
PS_Y        EQU 2           ; DW y
PS_ANCHO    EQU 4           ; DW su ancho
PS_N        EQU 6           ; DB las pestañas (hasta 16)
PS_ELEGIDA  EQU 7           ; DB la elegida
PS_TEXTOS   EQU 8           ; DW sus nombres (DW uno, otro...)
PS_FLAGS    EQU 10          ; DB PSF_*
PS_MARCAS   EQU 11          ; DW las marcadas (bit n: la n)
PS_PRIMERA  EQU 13          ; DB la primera que se ve
PS_TAM      EQU 14
PSF_CERRAR  EQU 1
PSF_GRIS    EQU 2
    IFDEF HD                ; (la HD: la de CTL_MEDIDAS)
PS_ALTO     EQU 22          ; la tira (21 y la raya)
PS_CERRAR_W EQU 16          ; la casilla de cerrar (los últimos de una pestaña)
    ELSE
PS_ALTO     EQU 12          ; la tira (11 y la raya)
PS_CERRAR_W EQU 12          ; la casilla de cerrar (los últimos de una pestaña)
    ENDIF
PS_FLECHAS  EQU 32          ; lo de las flechas, a la derecha (dos de 16)
