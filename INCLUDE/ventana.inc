; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; ventana.inc - La ventana del sistema (SIS_V_ABRE: VA_*, VP_*), la misma en
; las dos familias: solo cambia lo que ocupan la y y los altos. La incluyen
; clasica/sis_pantalla.inc y hd/hd_ventana.inc.
; ============================================================

; ---- La ventana (SIS_V_ABRE). La x, múltiplo de 4 (en la HD, de 8). Es del
; sistema (docs/reglas-ardesk.md, S3c): el programa la abre con una de estas
; como modelo y la nombra por su número (1-8) o por su copia ----
    IFDEF HD
VA_YTAM     EQU 2           ; (la y y los altos: de 16 bits, 480 líneas)
    ELSE
VA_YTAM     EQU 1           ; (de 8: 212 líneas)
    ENDIF
VA_X        EQU 0           ; DW
VA_Y        EQU 2           ; la y: DB; en la HD, DW (VA_YTAM)
VA_ANCHO    EQU VA_Y + VA_YTAM ; DW
VA_ALTO     EQU VA_ANCHO + 2    ; como la y
VA_TITULO   EQU VA_ALTO + VA_YTAM ; DW el título (0: sin él)
VA_PIEZAS   EQU VA_TITULO + 2   ; DB las piezas (VP_*)
VA_BOTONES  EQU VA_PIEZAS + 1   ; DW los botones (DW texto, acción; ...; DW 0:
                            ; un clic da SE_BOTON con la acción). Un botón
                            ; con un dibujo: su texto, DB 1, DW el dibujo
                            ; (24 x 10 puntos, 2 bits: 10 filas de 6 bytes)
                            ; y su nombre (sale en la línea de estado con el
                            ; puntero encima). Un texto FFFFh (la acción, 0):
                            ; la línea de estado (VP_ESTADO), ahí, en la fila
                            ; de los botones, hasta el lado derecho (abajo, nada)
VA_MIN_ANCHO EQU VA_BOTONES + 2 ; DW lo mínimo, con VP_TAMANO
VA_MIN_ALTO EQU VA_MIN_ANCHO + 2 ; como la y
VA_V_TOTAL  EQU VA_MIN_ALTO + VA_YTAM ; DW la barra vertical: el total (filas...),
VA_V_VISTA  EQU VA_V_TOTAL + 2  ; DW lo que se ve
VA_V_POS    EQU VA_V_TOTAL + 4  ; DW y desde dónde (lo mueve el sistema: SE_BARRA)
VA_H_TOTAL  EQU VA_V_TOTAL + 6  ; DW la horizontal, igual
VA_H_VISTA  EQU VA_V_TOTAL + 8  ; DW
VA_H_POS    EQU VA_V_TOTAL + 10 ; DW
VA_NUM      EQU VA_V_TOTAL + 12 ; DB su número (lo pone el sistema, en la copia)
VA_TAM      EQU VA_NUM + 1
VP_BOTONES  EQU 1           ; una barra de botones, bajo el título
VP_ESTADO   EQU 2           ; una línea de estado, abajo
VP_VERTICAL EQU 4           ; una barra de desplazamiento vertical
VP_HORIZONTAL EQU 8         ; y horizontal
VP_MOVER    EQU 16          ; el usuario la puede mover (la barra de título)
VP_TAMANO   EQU 32          ; y cambiar de tamaño (el cuadro de la esquina:
                            ; hasta VA_MIN_ANCHO x VA_MIN_ALTO, y no menos de
                            ; 96 x 48). Las dos: SE_TAMANO
VP_SIN_MARCO EQU 128        ; sin marco ni nada: lo de dentro, toda ella (la
                            ; aplicación congelada, en DESK: docs/convivencia.md)
VP_MENUS    EQU 64          ; una barra de menús, bajo el título (sus menús:
                            ; SIS_V_MENUS; con VP_BOTONES, los botones debajo)
