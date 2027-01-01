; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; drivers/vid.inc - La interfaz del driver de pantalla (VID_*): antes en
; sis.inc, que lo incluye (docs/desk-v9990-diseno.md; docs/orden-codigo.md).
; ============================================================

; ---- El driver de pantalla (docs/desk-v9990-diseno.md): en la página 3,
; de C100h a C3FFh, siempre a la vista, el mismo sitio para todos. La
; librería (lib/dibujo.asm) y el sistema solo hablan con el VDP por aquí:
; para otra tarjeta, otro driver, sin cambiar el núcleo ni los programas.
; El que viene en el sistema es el del V9938 (SCREEN 6: vid9938.asm); el
; sistema pone el que toque al arrancar. Es parte de la imagen del bloque
; (el cargador y ARLANZA lo copian con él: SIS_IMAGEN_TAM).
; Las entradas no cambian nunca de sitio; las nuevas, detrás. Las
; coordenadas de las órdenes, en puntos (X 0-2047, Y 0-4095); la VRAM desde
; la CPU, con direcciones de SCREEN 6 (Y*128 + X/4: 4 puntos por byte, 2
; bits por punto), que el driver lleva a las suyas; los colores, índices de
; la paleta (0-15; en SCREEN 6, 0-3) ----
VID_DIR     EQU 0C100h
VID_TAM     EQU 300h        ; (768 bytes: el del V9990, con su aceleración)
VID_ESPERA  EQU VID_DIR+0   ; espera a que acabe la orden. Solo cambia AF
VID_ORDEN   EQU VID_DIR+3   ; la orden de HL: 15 bytes como R#32-46 del
                            ; V9938 (SX, SY, DX, DY, NX, NY, CLR, ARG, CMR:
                            ; HMMV, HMMM, LMMV, LMMM, con su operación).
                            ; Espera a la anterior. Cambia AF, BC, HL
VID_ESCRIBE_EN EQU VID_DIR+6 ; escribir en la VRAM desde la dirección A:HL
                            ; (A = el bit 16). Cambia AF, B
VID_LEE_EN  EQU VID_DIR+9   ; leer de la VRAM desde A:HL. Cambia AF, B
VID_ENVIA   EQU VID_DIR+12  ; escribe B bytes de HL. Cambia AF, B, HL
VID_BYTE    EQU VID_DIR+15  ; escribe el byte A. Conserva BC, DE, HL
VID_RECIBE  EQU VID_DIR+18  ; A = el byte siguiente. Conserva BC, DE, HL
VID_MODO    EQU VID_DIR+21  ; la pantalla de ARdesk: A = 0, apagada; 1, como
                            ; estaba (encendida). Sale con el VDP esperado.
                            ; B = el idioma (cfg_idioma), para el aviso de la
                            ; pantalla del MSX (vid_aviso.inc: el V9938, nada).
                            ; Cambia AF, BC, HL
VID_ENCIENDE EQU VID_DIR+24 ; enciende la pantalla. Cambia AF
VID_PALETA  EQU VID_DIR+27  ; los colores 0 a B-1, de HL (2 bytes por color,
                            ; como el V9938: rojo*16 + azul, verde). Cambia
                            ; AF, BC, HL
VID_PUNTERO_FORMA EQU VID_DIR+30 ; la forma del puntero, de HL: dos dibujos
                            ; de 16x16 (contorno y relleno; 32 bytes cada
                            ; uno, columna izquierda y derecha, como un
                            ; sprite), cada punto 2 de ancho; escondido.
                            ; Cambia AF, BC, HL
VID_PUNTERO EQU VID_DIR+33  ; el puntero, a la vista, con su punta en (HL,
                            ; A). Cambia AF, B, HL
VID_PUNTERO_FUERA EQU VID_DIR+36 ; lo esconde. A = 0: del todo (en el
                            ; V9938, los sprites apagados: dibuja más
                            ; deprisa); 1: solo él (los sprites de un
                            ; juego siguen). Cambia AF, B, HL
VID_TIPO    EQU VID_DIR+3*13 ; (DB) 0: V9938, SCREEN 6; 1: V9990, B3
VID_COLORES EQU VID_TIPO+1  ; (DB) cuántos colores (4 o 16)
VID_ANCHO   EQU VID_TIPO+2  ; (DW) la pantalla, en puntos
VID_ALTO    EQU VID_TIPO+4  ; (DW)
; (las entradas nuevas, desde VID_TIPO+6)
VID_ORDEN_SIGUE EQU VID_TIPO+6 ; la última orden de VID_ORDEN, otra vez, con
                            ; las coordenadas de HL (SX, SY, DX, DY, NX, NY: los
                            ; 12 primeros bytes de una orden; la operación, el
                            ; color, ARG, como estaban: las letras de una
                            ; línea). Espera a la anterior. Cambia AF, BC, HL
VID_COL     EQU VID_TIPO+9  ; (DS CO_N) la tabla de los colores: de un color de
                            ; ARdesk (CO_*, PC_*: sis.inc) al de la tarjeta
                            ; (la clásica: drivers/col_clasica.inc)
VID_NAT_EN  EQU VID_COL+CO_N ; escribir en la VRAM desde A:HL, la dirección
                            ; del chip (el V9938: como VID_ESCRIBE_EN; el
                            ; V9990: A = los bits 16-18, 2 puntos por byte).
                            ; Cambia AF, B
VID_CRUDO   EQU VID_NAT_EN+3 ; escribe B bytes de HL tal cual (0: 256), tras
                            ; VID_NAT_EN. Cambia AF, BC, HL
VID_CHIP    EQU VID_CRUDO+3 ; una orden del chip con sus registros: B bytes
                            ; de HL desde R#32 (el V9938, hasta R#46; el V9990,
                            ; hasta R#52, que la empieza). Espera a la
                            ; anterior. Para lo que solo sabe hacer un chip
                            ; (FIJA.ARM: las letras con CMMM en el V9990).
                            ; El V9968, con 16 bytes: el 16.º, R#30 (los
                            ; bancos de la orden; FIJA.ARM, LFMM con la letra
                            ; en el banco 1), y R#12 = 0.
                            ; Cambia AF, BC, HL
; (los datos del driver, docs/estudio-tres-chips.md 5.3, y su segmento, 5.4)
VID_SEG     EQU VID_CHIP+3  ; (DB) el segmento del driver: lo que no cabe en
                            ; estos 768 bytes, en la memoria ampliada (16 KB,
                            ; de usuario: el DOS lo devuelve al acabar DESK).
                            ; En el fichero, 1: lo pide (el cargador lee lo
                            ; de detrás de los 768 en un segmento y pone aquí
                            ; su número); 0: no tiene. El driver lo pone en la
                            ; página 2 (VID_PUT2) solo mientras hace lo suyo,
                            ; como los módulos del sistema: lo que se le pasa,
                            ; en las páginas 0, 1 o 3, o copiado antes
VID_PANTALLA EQU VID_SEG+1  ; (DW) los colores que tiene la pantalla (4, 16,
                            ; 256, 32768); los del sistema, VID_COLORES
VID_PUEDE   EQU VID_PANTALLA+2 ; (DB) lo que hace deprisa el chip: VP_*
VP_LETRAS   EQU 1           ; las letras, cada una una orden con su tinta y su
                            ; fondo (V9990: CMMM; FIJA.ARM, letra_fija)
VP_PUNTOS   EQU 2           ; copiar y rellenar punto a punto (el V9938, en
                            ; SCREEN 6, de 4 en 4)
VP_GUARDA   EQU 8           ; VRAM de sobra para guardar lo que tapan menús y
                            ; avisos
VID_PUT2    EQU VID_PUEDE+1 ; (JP) PUT_P2 del DOS (lo pone el cargador, si
VID_GET2    EQU VID_PUT2+3  ; (JP) GET_P2          el driver tiene segmento)
VID_ESTA    EQU VID_GET2+3  ; (DW) dónde está, desde VID_DIR, la rutina que
                            ; dice si está su chip (NC: sí; cambia AF). La
                            ; ejecuta el cargador donde lee el fichero (solo
                            ; saltos relativos), antes de pedirle segmento y
                            ; de ponerlo en su sitio. El del V9938, en el
                            ; sistema, no la tiene (0)
VID_VRAM    EQU VID_ESTA+2  ; (DB, DW) la VRAM libre del chip (fuera de la
                            ; pantalla y de lo del sistema): su primera
                            ; dirección, como VID_NAT_EN (A, HL); para quien
                            ; la use mientras está abierto (no se reparte ni
                            ; se guarda: ARIRC, sus letras en el V9968)
VID_VRAM_KB EQU VID_VRAM+3  ; (DW) cuántos KB desde ahí (0: ninguno; el V9938:
                            ; lo de fuera de la pantalla lo reparte el
                            ; sistema, SIS_P_VRAM_PIDE)
VID_CRUDO_LEE EQU VID_VRAM_KB+2 ; (JP) lee B bytes tal cual (0: 256) a HL, tras
                            ; VID_LEE_EN: los de la VRAM del chip (el V9990 y
                            ; el V9968: 2 puntos de 4 bits por byte, desde el
                            ; doble de la dirección de SCREEN 6). Para los
                            ; trozos de 16 colores de la clásica (CTL_VRAM:
                            ; sis3_trozos.asm). Cambia AF, BC, HL
VID_TARJETA EQU VID_CRUDO_LEE+3 ; (DB) qué tarjeta: 0, la del chip (el V9938,
                            ; el V9968, un V9990 de verdad u openMSX); con la
                            ; V9990, como el instalador (V90_DETECTA): 1, un
                            ; chip de verdad; 2, la WonderTANG Estándar; 3, la
                            ; Pro; 4, la Origin. Lo pone VID_MODO la primera vez
VID_VRAM_TOT EQU VID_TARJETA+1 ; (DW) cuántos KB de VRAM tiene, medidos la
                            ; primera vez que se llama a VID_MODO (0: aún no).
                            ; El V9938, 128 (el arranque no sigue con menos).
                            ; Lo de más de 512 KB (los bancos de la Pro y del
                            ; V9968), aún sin usar
    IFNDEF HD               ; (la HD: los campos, desplazados)
    ASSERT VID_VRAM_TOT == VID_DIR + 6Eh   ; (modulos/esteacc.asm: VID_TOT_C)
    ENDIF
VID_NAT_LEE EQU VID_VRAM_TOT+2 ; (JP) leer de la VRAM desde A:HL, la dirección
                            ; del chip (como VID_NAT_EN: la VRAM libre,
                            ; VID_VRAM); luego, VID_CRUDO_LEE. El V9938, nada
                            ; (no tiene VRAM libre). Cambia AF, B
VID_FIN     EQU VID_DIR+VID_TAM
    IFNDEF HD               ; (la HD: el bloque y su reserva, sis.inc)
SIS_IMAGEN_TAM EQU SIS_BLOQUE_TAM + VID_TAM ; (el bloque y el driver)
    ENDIF
