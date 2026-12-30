; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; colores.inc - Los nombres de los colores de ARdesk (docs/interfaz-pantalla.md,
; 18.10), los mismos en las dos familias. Los incluyen sis.inc y
; clasica/pantalla_defs.inc (los módulos, que no llevan sis.inc); se puede
; incluir dos veces.
; ============================================================
    IFNDEF COLORES_INC
    DEFINE COLORES_INC

; ---- Los colores (docs/interfaz-pantalla.md, 18.10): un byte. 0-15, los 16
; con nombre (los del Macintosh en 16 colores: el contenido, los dibujos
; propios); 16-31, los papeles del interfaz. Cada tarjeta los traduce con su
; tabla (VID_COL: la clásica, a sus 4; los 4 primeros, los de SCREEN 6) ----
CO_GRIS_CLARO   EQU 0
CO_NEGRO        EQU 1
CO_BLANCO       EQU 2       ; (el papel: el fondo de los documentos, los campos
CO_GRIS_OSCURO  EQU 3       ; y las listas)
CO_AMARILLO     EQU 4
CO_NARANJA      EQU 5
CO_ROJO         EQU 6
CO_MAGENTA      EQU 7
CO_MORADO       EQU 8
CO_AZUL         EQU 9
CO_CIAN         EQU 10
CO_VERDE        EQU 11
CO_VERDE_OSCURO EQU 12
CO_MARRON       EQU 13
CO_TOSTADO      EQU 14
CO_GRIS_MEDIO   EQU 15
PC_VENTANA      EQU 16      ; el fondo de la ventana y de los formularios
PC_MARCO        EQU 17      ; los marcos y las rayas
PC_BOTON        EQU 18      ; la cara de un botón (y la fila de títulos de una lista)
PC_LUZ          EQU 19      ; el relieve: lo claro
PC_SOMBRA       EQU 20      ; y lo oscuro
PC_ELEGIDO      EQU 21      ; el fondo de lo elegido
PC_LETRA_ELEGIDO EQU 22     ; y sus letras
PC_GRIS         EQU 23      ; lo que no se puede usar
PC_ACENTO       EQU 24      ; el foco, el botón por defecto
PC_ENLACE       EQU 25      ; un enlace
PC_AVISO        EQU 26      ; un error, un aviso
PC_TITULO       EQU 27      ; la barra de título de la ventana de delante
PC_TITULO_INACTIVA EQU 28   ; y de las de atrás
PC_ESCRITORIO   EQU 29      ; el fondo del escritorio
PC_CABECERA     EQU 30      ; la tira gris claro: las cabeceras (de una rejilla,
                            ; de una lista) y la tira de las pestañas
    IFDEF HD                ; (la HD: los cambian sus ajustes de color)
PC_VISOR        EQU 31      ; el fondo de un visor (el de la Calculadora)
PC_LETRA_VISOR  EQU 32      ; y sus letras
CO_N            EQU 64      ; (cuántos: su tabla; potencia de 2, como la
                            ; clásica: COLOR_REAL lee con AND CO_N-1)
    ELSE                    ; (la clásica: no se cambian; los de siempre, y
PC_VISOR        EQU CO_BLANCO ; su tabla, VID_COL, sin entradas de más)
PC_LETRA_VISOR  EQU CO_NEGRO
CO_N            EQU 32      ; (cuántos: la tabla VID_COL; potencia de 2:
                            ; COLOR_REAL lee con AND CO_N-1)
    ENDIF

    ENDIF
