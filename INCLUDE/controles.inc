; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; lib/controles.inc - El formulario: su estructura y sus constantes. La incluyen
; lib/controles.asm y los programas que lo piden al sistema (CTL FORM_*:
; sis.inc; docs/interfaz-pantalla.md, 11)
; ============================================================

; (x e y, desde lo de dentro de la ventana: docs/interfaz-pantalla.md, 11.3)
CT_TIPO     EQU 0           ; DB CTT_*
CT_X        EQU 1           ; DW
CT_Y        EQU 3           ; DW
CT_ANCHO    EQU 5           ; DW (la caja: campo, lista, botón)
CT_TEXTO    EQU 7           ; DW la etiqueta, el texto (la lista: sus textos)
CT_DATO     EQU 9           ; DW su valor (el campo: su AT_*)
CT_ARG      EQU 11          ; DB opción: la suya; lista: cuántas; botón: CTB_*
CT_ACCION   EQU 12          ; DW (0: ninguna)
CT_FLAGS    EQU 14          ; DB CTF_*
CT_TAM      EQU 15
CTT_ETIQUETA EQU 0
CTT_BOTON   EQU 1
CTT_CASILLA EQU 2
CTT_OPCION  EQU 3
CTT_CAMPO   EQU 4
CTT_LISTA   EQU 5
CTT_SEGUIDOS EQU 6          ; botones seguidos, uno elegido (docs/decisiones-hd.md,
                            ; B2; docs/panel-comun.md): CT_ANCHO, el de cada uno
                            ; (el byte de abajo) y cuántos por fila (el de arriba;
                            ; 0: todos en una); CT_TEXTO, sus textos, uno tras
                            ; otro (cada uno con su 0) o, menos de 256, cuadros
                            ; que pinta la familia (SG_TRAMAS, SG_COLORES); CT_DATO,
                            ; el elegido (un byte); CT_ARG, cuántos. No se les
                            ; ve el foco (ni a las listas con CTF_CAJA): FORM no
                            ; los pinta otra vez al moverlo (fm_foco_i)
SG_TRAMAS   EQU 0           ; (CT_TEXTO: las tramas del escritorio)
SG_COLORES  EQU 1           ; (los colores de la paleta: la HD)
SG_HUECO    EQU 4           ; (entre uno y otro)
CTB_DEFECTO EQU 1
CTF_GRIS    EQU 1
CTF_OCULTO  EQU 2
CTF_CAJA    EQU 4           ; (la lista: sin flecha, como una caja de los
                            ; seguidos, con la elegida en medio y de SG_ALTO;
                            ; se despliega igual. El idioma del Panel)
FM_N        EQU 0
FM_FOCO     EQU 1
FM_CTL      EQU 2
    IFDEF HD
CT_ALTO     EQU 22          ; (la HD)
SG_ALTO     EQU CT_ALTO     ; (los seguidos: la HD, los suyos)
    ELSE
CT_ALTO     EQU 11
SG_ALTO     EQU 14          ; (los seguidos, como las cajas del Panel de control)
    ENDIF
FM_LISTA_MAX EQU 16         ; (las de una lista, como mucho)
