; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; clasica/pantalla_defs.inc - Las constantes de la pantalla de la familia
; clásica (512x212, SCREEN 6): antes en defs.asm. Quien dibuja lo incluye
; detrás de defs.asm; la base no (docs/orden-codigo.md).
; ============================================================

; ---- Puertos del VDP ----
    IFNDEF EN_V9968         ; (los del cartucho: arpaint/ap_v9968.inc)
VDP_DATA    EQU 98h
VDP_CTRL    EQU 99h
VDP_IND     EQU 9Bh
    ENDIF

; ---- VRAM en SCREEN 6 (GRAPHIC 5): 512 x 212, 4 colores ----
; 1 byte = 4 píxeles (2 bits cada uno); 128 bytes por línea.
; Coordenadas de los comandos: 512 x 1024 (4 páginas de 256 líneas).
; Los comandos por bytes (HMMV/HMMM) ignoran los 2 bits bajos de X:
; X y anchos de esos comandos, múltiplos de 4.
PANT_ANCHO  EQU 512
PANT_ALTO   EQU 212
SPR_PAT     EQU 7800h       ; patrones de sprites (R#6: de 2 en 2 KB; el 7A00h
                            ; del TH, Apéndice 5, no puede ser)
SPR_COL     EQU 7400h       ; colores de sprites (512 bytes antes de atributos)
SPR_ATR     EQU 7600h       ; atributos de sprites
; La letra del sistema (sis_letra.asm), en la línea 212 de la página 0
FNT_VRAM    EQU 6A00h       ; (por filas: la fila y de la letra c, en FNT_VRAM +
                            ; y*256 + c)
FNT_RESTO   EQU FNT_VRAM+256*8  ; (la negrita y la firma)
; El ratón de la carga (RATON.SPR: sis3_anima.asm; detrás de los dibujos de
; los programas de los grupos, ICONOS_DIN_Y: los ASSERT, en anima.asm)
AN_VRAM     EQU 720 * 128   ; (17 bits: 16800h)
AN_TAM      EQU 48 * 128    ; (RATON.SPR, entero)
AN_TABLA    EQU 16A00h      ; los atributos del fotograma 0 (los demás,
                            ; 400h más allá cada uno; los colores, 200h antes)
AN_PATRONES EQU 17800h
FONDO_Y     EQU 256         ; página 1: copia del fondo del escritorio
JUEGOS_Y    EQU 512         ; página 2: juegos de letras, 24 líneas cada uno
JUEGO_ALTO  EQU 24          ; (3 bandas de 64 letras: las 96 y las 96 extra)
JUEGOS_SIS  EQU 2           ; (los del sistema: negro sobre blanco, normal y
                            ; negrita; los demás colores, con un relleno)
VRAM_Y      EQU JUEGOS_Y + JUEGOS_SIS*JUEGO_ALTO ; la VRAM que se pide (SIS_P_VRAM_PIDE:
VRAM_FIN    EQU JUEGOS_Y + 8*16  ; sis_vram.asm), hasta los iconos de los grupos
VRAM_TROZOS EQU (VRAM_FIN - VRAM_Y) / 16
FONDO_TIRA  EQU FONDO_Y + 208 ; (y con un programa que se queda la pantalla,
FONDO_TROZOS EQU 13         ; para CTL_VRAM, la copia del fondo: 208 líneas;
                            ; la trama, en las 4 de detrás)
    ASSERT FONDO_Y + FONDO_TROZOS*16 == FONDO_TIRA && (FONDO_TIRA & 3) == 0
    ASSERT (VRAM_Y & 15) == 0 && VRAM_TROZOS == 5
    IFDEF ES_SIS
MAX_JUEGOS  EQU 8           ; (los de DESK: SIS_JUEGOS)
    ELSE
MAX_JUEGOS  EQU 8           ; (detrás, los iconos de los programas de los
    ENDIF
ICONOS_DIN_Y EQU JUEGOS_Y + MAX_JUEGOS*16
ICONOS_Y    EQU 768         ; página 3: dibujos de los iconos

; ---- Colores (paleta propia, ver VDP_INIT; los de ARdesk, CO_* y PC_*:
; colores.inc) ----
    INCLUDE "colores.inc"
C_GRIS_CLARO EQU 0
C_NEGRO     EQU 1
C_BLANCO    EQU 2
C_GRIS      EQU 3           ; gris oscuro

; ---- Aspecto ----
MENU_ALTO   EQU 12          ; barra de menús (Y 0-11)
