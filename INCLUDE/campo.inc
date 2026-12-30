; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; lib/campo.inc - El campo: su estructura y sus constantes. La incluyen
; lib/campo.asm y los programas que lo piden al sistema (CTL FORM_*, los campos:
; sis.inc; docs/interfaz-pantalla.md, 11)
; ============================================================

AT_TEXTO    EQU 0           ; DW el texto (acabado en 0)
AT_MAX      EQU 2           ; DW las letras que caben (sin el 0)
AT_CURSOR   EQU 4           ; DW el cursor (desde el principio del texto)
AT_ANCLA    EQU 6           ; DW el otro extremo de lo elegido (AT_SIN: nada)
AT_DESPL    EQU 8           ; DB la primera línea que se ve (un campo: la primera letra)
AT_X        EQU 9           ; DW la primera letra: x
AT_Y        EQU 11          ; DB y
AT_COLS     EQU 12          ; DB las columnas (el ajuste de línea)
AT_FILAS    EQU 13          ; DB las filas que se ven
AT_FONDO    EQU 14          ; DB el color del fondo (la tinta, C_NEGRO)
AT_FLAGS    EQU 15          ; DB AT_LINEA, AT_CAMBIO, AT_OCULTA, AT_SIN_CURSOR
AT_FILTRO   EQU 16          ; DW lo que se puede escribir (0: LETRA_VALIDA)
AT_TAM      EQU 18
AT_LINEA    EQU 1           ; (AT_FLAGS) una sola línea: un campo
AT_CAMBIO   EQU 2           ; (AT_FLAGS) el texto ha cambiado (lo pone el editor)
AT_OCULTA   EQU 4           ; (AT_FLAGS) no se ve: no se dibuja
AT_SIN_CURSOR EQU 8         ; (AT_FLAGS) un campo, sin el cursor (CAMPO_DIBUJA)
AT_SIN      EQU 0FFFFh      ; (AT_ANCLA) sin nada elegido
AT_R_TODO   EQU 1           ; (lo que devuelven) dibujarlo todo otra vez

; (las teclas: como cola.asm y marco.asm)
AT_K_BS     EQU 8
AT_K_TAB    EQU 9
AT_K_ENTER  EQU 13
AT_K_ESC    EQU 27
AT_K_SUPR   EQU 7Fh
AT_K_DER    EQU 1Ch
AT_K_IZQ    EQU 1Dh
AT_K_ARRIBA EQU 1Eh
AT_K_ABAJO  EQU 1Fh
