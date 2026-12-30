; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; clasica/sis_pantalla.inc - Lo del sistema que depende de la pantalla clásica:
; la ventana a toda la pantalla (VA_COMPLETA_*) y los
; estilos del texto (SIS_T_TEXTO: ST_*, con los colores). Antes en sis.inc;
; quien dibuja lo incluye detrás (docs/orden-codigo.md).
; ============================================================

    INCLUDE "ventana.inc"       ; (la ventana: VA_*, VP_*)
; A toda la pantalla: x 0, y 11 (la raya de la barra de menús), 512 x 201
VA_COMPLETA_Y EQU MENU_ALTO-1
VA_COMPLETA_ALTO EQU PANT_ALTO-MENU_ALTO+1

; ---- El estilo de los textos (SIS_T_TEXTO: B): tinta * 4 + fondo (los
; colores C_*: defs.asm), y ST_NEGRITA ----
ST_NEGRITA  EQU 80h
ST_NORMAL   EQU C_NEGRO*4 + C_BLANCO    ; negro sobre blanco
ST_BLANCO   EQU C_BLANCO*4 + C_NEGRO    ; blanco sobre negro
