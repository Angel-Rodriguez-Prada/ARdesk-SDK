; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; hd/hd_ventana.inc - La ventana de la HD (SIS_V_ABRE: VA_*, VP_*): los
; mismos nombres que en la clásica (clasica/sis_pantalla.inc), con la y y el
; alto de 16 bits; la x y el ancho, de 8 en 8 (docs/hd-estudio.md, decisión
; 4: el sistema los redondea). Lo común (sis_v_tabla.asm) los usa por su
; nombre. Detrás, lo del sistema de la HD (VW_*: su imagen...).
; ============================================================

; ---- El modelo (en el programa) y la copia ----
    INCLUDE "ventana.inc"       ; (VA_*, VP_*: las dos familias)
VA_COMPLETA_Y EQU MENU_ALTO - 1 ; (una ventana a toda la pantalla, bajo la
VA_COMPLETA_ALTO EQU PANT_ALTO - MENU_ALTO + 1 ; barra de menús: Disco)
; La ventana de las utilidades (ARK y DSK; Disco, a toda la pantalla; Angel, 3-12: «este tipo de
; aplicaciones quedarían mejor en ventana»): en medio, bajo la barra de
; menús, y se puede mover. La clásica, a toda la pantalla: en 512 x 212 no
; caben en menos (docs/decisiones-hd.md: las utilidades, en ventana)
VA_UTIL_ANCHO EQU 560
VA_UTIL_ALTO EQU 340          ; (no más de las 362 líneas de las imágenes de
                            ; las ventanas, hd_imagenes.asm: si no, sin imagen,
                            ; lo destapado queda gris hasta el siguiente evento)
VA_UTIL_X   EQU (PANT_ANCHO - VA_UTIL_ANCHO) / 2
VA_UTIL_Y   EQU MENU_ALTO + (PANT_ALTO - MENU_ALTO - VA_UTIL_ALTO) / 2

; ---- La ventana del sistema (sw_ventanas): el modelo, su copia en el
; programa y lo de la HD ----
SW_MAX      EQU 8
VA_COPIA    EQU VA_TAM      ; DW su copia en el programa (0: sin ella)
VW_IMAGEN   EQU VA_TAM + 2  ; DB 1: tiene su imagen en la VRAM (paso 3b)
VW_IMG_X    EQU VA_TAM + 3  ; DW dónde
VW_IMG_Y    EQU VA_TAM + 5  ; DW
VW_AJENA    EQU VA_TAM + 7  ; DB de quién, si no es del que está delante (0):
                            ; 1, DESK; si no, el segmento SIS_CONVIVE de un
                            ; programa parado: nunca 0 a 3, los del TPA
                            ; (hd_congela.asm)
SWV_TAM     EQU VA_TAM + 8

; ---- Su aspecto (en puntos) ----
VT_ALTO     EQU 20          ; la barra de título y su raya
VT_ESTADO   EQU 19          ; la línea de estado (VP_ESTADO), con su raya
VB_ALTO     EQU 24          ; la barra de botones (VP_BOTONES), con su raya
VBOT_ALTO   EQU 20          ; un botón (con las letras de 15 filas: la
                            ; clásica, 18 y 14 con las de 8; hd_botones.asm)
VT_SOMBRA   EQU 2           ; la sombra, a la derecha y abajo
VT_TITULO_MAX EQU 48        ; las letras del título, como mucho
VT_CUADRO   EQU 16          ; el cuadro de tamaño (VP_TAMANO), en la esquina
                            ; de abajo a la derecha, dentro del marco
VT_BARRA    EQU 16          ; las barras de desplazamiento (VP_VERTICAL,
                            ; VP_HORIZONTAL), con su raya: dentro del marco
VT_MIN_ANCHO EQU 96         ; cambiándole el tamaño, no menos (ni de
VT_MIN_ALTO EQU 64          ; VA_MIN_ANCHO x VA_MIN_ALTO)
