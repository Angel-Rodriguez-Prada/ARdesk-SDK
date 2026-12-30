; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; lib/lista.inc - La lista: su estructura (LS_*) y sus constantes. La
; incluyen lib/lista.asm y los programas que la piden al sistema (CTL
; LISTA_*: sis.inc; docs/interfaz-pantalla.md, 11)
; ============================================================

; (x e y, desde lo de dentro de la ventana: docs/interfaz-pantalla.md, 11.3)
LS_X        EQU 0           ; DW x (múltiplo de 4)
LS_Y        EQU 2           ; DW y
LS_ANCHO    EQU 4           ; DW (con la barra)
LS_ALTO     EQU 6           ; DW
LS_N        EQU 8           ; DW las filas
LS_PRIMERA  EQU 10          ; DW la primera que se ve
LS_ELEGIDA  EQU 12          ; DW la elegida (LS_NINGUNA)
LS_COLS     EQU 14          ; DW las columnas
LS_TEXTO    EQU 16          ; DW la rutina de los textos
LS_FLAGS    EQU 18          ; DB LSF_*
LS_CASILLA  EQU 19          ; DW la rutina de las casillas
LS_ESTADO   EQU 21          ; DB (suyo) lo que se tiene pulsado: LSE_*
LS_CUENTA   EQU 22          ; DB (suyo) las imágenes hasta repetir
LS_AGARRE   EQU 23          ; DB (suyo) dónde se agarró el ascensor
LS_ULTIMA   EQU 24          ; DW (suyo) la fila del último clic
LS_T        EQU 26          ; DW (suyo) y cuándo (JIFFY)
LS_PINTA    EQU 28          ; DW la rutina de lo suyo de cada fila (0: nada)
LS_TAM      EQU 30
LSF_TITULOS EQU 1           ; con la fila de los títulos
LSF_CASILLAS EQU 2          ; cada fila, con su casilla
LC_DERECHA  EQU 1
LS_NINGUNA  EQU 0FFFFh
LSC_NADA    EQU 0
LSC_FILA    EQU 1
LSC_DOBLE   EQU 2
LSC_TITULO  EQU 3
LSC_CASILLA EQU 4
LSE_NADA    EQU 0
LSE_ARRIBA  EQU 1
LSE_ABAJO   EQU 2
LSE_PAG_ARRIBA EQU 3
LSE_PAG_ABAJO EQU 4
LSE_ASCENSOR EQU 5
    IFDEF HD                ; (la HD: las de CTL_MEDIDAS)
LS_FILA_H   EQU 18
LS_BARRA_W  EQU 16
LS_ASC_H    EQU 16
LS_FLECHA_H EQU 16          ; (cada flecha de la barra, con su raya)
LS_CASILLA_W EQU 18         ; (la casilla de cada fila, a la izquierda: un clic)
    ELSE
LS_FILA_H   EQU 10
LS_BARRA_W  EQU 16
LS_ASC_H    EQU 8
LS_FLECHA_H EQU 11          ; (cada flecha de la barra, con su raya)
LS_CASILLA_W EQU 13         ; (la casilla de cada fila, a la izquierda: un clic)
    ENDIF
LS_DOBLE_T  EQU 30          ; (imágenes, como mucho, entre los dos clics)
