; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; hd/hd_defs.inc - La pantalla de la HD: sus medidas (lo que en la clásica
; es clasica/pantalla_defs.inc)
; ============================================================
; (PROVISIONAL, 1-12: las imágenes de las ventanas, también en la B6, hasta
; que DESK repinte lo descubierto deprisa (V_RECORTE: saltarse lo que cae
; fuera); sin ellas, mover pasaba de 99 a 801 ms. Quitarlo deja la B6 como
; la clásica (Angel y Verificación); docs/hd-desk.md, 71)
    DEFINE HD_IMAGENES
PANT_ANCHO  EQU 640
PANT_ALTO   EQU 480
; (Los números del tercer segmento de la HD, C3_*_HD: en sis.inc, en su
; bloque, tras HI_N)
MENU_ALTO   EQU 19          ; (la barra de menús: 18 y su raya)
HD_ESCRITORIO EQU CO_GRIS_MEDIO ; (el fondo del escritorio, de momento; con
                            ; DESK HD, sus ajustes de color: decisión 4)
PC_HD_N     EQU PC_LETRA_VISOR - PC_VENTANA + 1 ; los colores del interfaz (pc_tabla)
