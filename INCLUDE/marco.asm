; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; marco.asm - El marco de las aplicaciones del sistema (SIS: sis.inc;
; docs/sistema-ardesk.md, la capa 2): el arranque, el bucle de eventos y el
; reparto a los ganchos de la aplicación. Solo usa el sistema.
;
; El fuente de la aplicación:
;       ORG 0100h
;       INCLUDE "defs.asm"
;       INCLUDE "sis.inc"
;       JP MARCO_ARRANCA
;       ... (su código, sus ganchos)
;       INCLUDE "marco.asm"
;       ... (sus datos)
;
; Los ganchos (todos; uno que no haga nada, un RET):
; - APP_INICIO: lo suyo antes de dibujar (la pantalla ya está abierta);
; - APP_DIBUJA: toda la pantalla;
; - APP_TECLA: C = la tecla (T_*: aquí, abajo);
; - APP_CLIC, APP_CLIC2 (el botón derecho): HL = x, E = y (la HD: DE = y,
;   como lo da su sistema; el marco no toca los registros);
; - APP_IMAGEN: en cada imagen sin nada más (para animar; 50 o 60 por
;   segundo).
; - APP_CERRAR: el cuadro de cierre de la ventana (lo normal: CALL
;   MARCO_SALIR, o preguntar antes);
; - APP_BARRA: una barra de desplazamiento movida: C = cuál (0 la vertical,
;   1 la horizontal), HL = desde dónde;
; - APP_TAMANO: la ventana, movida o de otro tamaño (por el usuario): lo de
;   dentro, otra vez (V_DENTRO; y las barras, si cambia lo que se ve). C = 1:
;   solo movida, y ya copiada por el sistema (basta con las medidas nuevas).
; - Si pinta ella su línea de estado (DEFINE APP_ESTADO_ZONAS, antes de
;   incluirlo; lib/estado.asm): APP_ESTADO, SE_ESTADO: C = 1, un clic en
;   ella (HL = x, E = y; la HD, DE = y); C = 0, otra vez entera.
; - Con varias ventanas (DEFINE APP_VENTANAS, antes de incluirlo):
;   APP_DIBUJA_V, lo de dentro de la ventana HL otra vez (SE_DIBUJA; HL =
;   0, el escritorio, con SIS V_ESCRITORIO). Sin él, SE_DIBUJA de su
;   ventana es como APP_TAMANO.
; Los menús (SIS M_PON, M_CONTEXTUAL) y los botones de la ventana: lo
; elegido llama a su acción (con A = 0).
; - Con los accesorios (DEFINE APP_ACCESORIOS, antes de incluirlo:
;   docs/accesorios.md): los eventos de la ventana de un accesorio van a su
;   módulo (ACC_EVENTO) y, al salir, se cierra (ACC_CIERRA). Para abrir uno:
;   LD A,ACC_NOTAS / CALL ACC_ABRE (base/acc_host.asm).
; - Si deja a medias lo suyo en cada evento (DEFINE APP_VUELTA, antes de incluirlo):
;   APP_VUELTA_F, tras cada evento (la página 2 de un programa que la cambia).
;   Y con DEFINE APP_ANTES, APP_ANTES_F, antes de la acción de un menú o un botón (conserva
;   HL y BC).
; - Si se queda la pantalla y se puede minimizar (F_MINI en tools/arp.py y
;   DEFINE APP_MINI, antes de incluirlo; solo la clásica): APP_VUELVE, al volver:
;   su barra de menús, la VRAM que pide y SIS V_REDIBUJA con HL = 0.
; Pueden cambiar todos los registros. Para acabar: CALL MARCO_SALIR (se
; sale al volver al marco, a DESK o al DOS).
; Y APP_SIS_MIN: la versión de la interfaz del sistema que necesita
; (SIS_INTERFAZ); sin el sistema o con uno más viejo, lo dice en el DOS
; (txt_marco_sin) y acaba.
; ============================================================

; ---- El arranque ----
MARCO_ARRANCA:
    LD HL,SIS_BLOQUE        ; ¿el sistema? "SIS" y su versión
    LD DE,marco_firma
    LD B,3
.firma:
    LD A,(DE)
    CP (HL)
    JP NZ,MARCO_SIN_SIS
    INC HL
    INC DE
    DJNZ .firma
    LD A,(HL)
    CP APP_SIS_MIN
    JP C,MARCO_SIN_SIS
    LD A,(SIS_SEG)          ; (y su segmento: sin él, lo de otra vez)
    OR A
    JP Z,MARCO_SIN_SIS
    SIS P_ABRE
    IFDEF BANCOS            ; (los bancos de código: banco_marco.asm)
    CALL RUTA_PREPARA
    CALL BANCOS_CARGA
    JP C,MARCO_SIN_BANCOS
    CALL BANCOS_COMUN
    ENDIF
    CALL APP_INICIO
    CALL APP_DIBUJA

; ---- El bucle: cada evento, a su gancho ----
MARCO_BUCLE:
BUCLE:                      ; (las pruebas: tools/lib.tcl, al_arrancar)
    SIS EV_SIGUIENTE
.evento:                    ; (un evento ya leído, de una aplicación: A, y lo suyo)
    IFDEF APP_MINI          ; (vuelve de estar minimizado)
    CP SE_VUELVE
    JR Z,.minimizado
    ENDIF
    IFDEF APP_ACCESORIOS    ; (los de la ventana de un accesorio, a su
    CALL ACC_EVENTO         ; módulo: base/acc_host.asm)
    JR C,.vuelta
    ENDIF
    CP SE_TECLA
    JR Z,.tecla
    CP SE_CLIC
    JR Z,.clic
    CP SE_CLIC2
    JR Z,.clic2
    CP SE_MENU
    JR Z,.menu
    CP SE_BOTON
    JR Z,.boton
    CP SE_CERRAR
    JR Z,.cerrar
    CP SE_BARRA
    JR Z,.barra
    CP SE_TAMANO
    JR Z,.tamano
    CP SE_DIBUJA
    JR Z,marco_dibuja
    IFDEF APP_ESTADO_ZONAS
    CP SE_ESTADO
    JR Z,.estado
    ENDIF
    CALL APP_IMAGEN         ; (SE_IMAGEN)
    JR .vuelta
    IFDEF APP_ESTADO_ZONAS
.estado:
    CALL APP_ESTADO
    JR .vuelta
    ENDIF
.menu:
    IFDEF FORM_SIS          ; (una lista desplegada de un formulario del
    PUSH HL                 ; sistema: CTL FORM_ELEGIDO, con lo elegido)
    LD DE,CTL_ELEGIDO
    OR A
    SBC HL,DE
    POP HL
    JR NZ,.menu_app
    LD A,C
    CTL FORM_ELEGIDO
    JR .vuelta
.menu_app:
    ENDIF
    LD A,C
    CALL marco_llama
    JR .vuelta
.boton:
    XOR A
    CALL marco_llama
    JR .vuelta
.cerrar:
    CALL APP_CERRAR
    JR .vuelta
.barra:
    CALL APP_BARRA
    JR .vuelta
.tamano:
    CALL APP_TAMANO
    JR .vuelta
    IFDEF APP_MINI
.minimizado:
    CALL APP_VUELVE
    JR .vuelta
    ENDIF
.tecla:
    CALL APP_TECLA
    JR .vuelta
.clic:
    CALL APP_CLIC
    JR .vuelta
.clic2:
    CALL APP_CLIC2
.vuelta:
    IFDEF APP_VUELTA
    CALL APP_VUELTA_F
    ENDIF
    LD A,(marco_salir)
    OR A
    JR Z,MARCO_BUCLE
    IFDEF APP_ACCESORIOS
    CALL ACC_CIERRA         ; (el accesorio abierto guarda lo suyo)
    ENDIF
marco_fin:
    IFDEF BANCOS            ; (el banco 0, la página 1 del TPA: el DOS
    XOR A                   ; vuelve con ella)
    CALL BANCO_PON
    ENDIF
    SIS SALIR               ; (a DESK o al DOS: no vuelve)

marco_llama:
    IFDEF APP_ANTES
    PUSH AF
    CALL APP_ANTES_F
    POP AF
    ENDIF
    JP (HL)

marco_dibuja:               ; (SE_DIBUJA)
    CALL marco_dibuja_uno
    JR BUCLE.vuelta
; (lo de dentro de la ventana HL otra vez: 0, el escritorio)
marco_dibuja_uno:
    IFDEF APP_VENTANAS
    JP APP_DIBUJA_V
    ELSE
    LD C,0
    LD A,H
    OR L
    RET Z
    JP APP_TAMANO
    ENDIF

; ---- El selector de ficheros: SIS D_FICHERO (HL = DF_*; devuelve lo
; mismo) y, en la clásica, lo que tapaba, ya otra vez al volver. Con tipos
; (DF_TIPOS) el selector no guarda lo de debajo: lo repinta el sistema, una
; ventana en cada evento; si el programa sacaba enseguida una pregunta o
; empezaba un trabajo largo, salía con el selector aún detrás (y las
; medidas, las suyas). Aquí, de una vez: con la rutina del marco
; (SIS V_DIBUJO), la ventana de arriba otra vez (SIS V_REDIBUJA, que se junta
; con lo que faltaba). El hueco de DESK, en el siguiente evento. Un
; programa sin selector y sin sitio (ARIRC) pone DEFINE MARCO_SIN_FICHERO.
; (No IFUSED: marco.asm va antes de quien la usa y, en la pasada 2, aún no
; consta; lo de detrás se corría 5 bytes y ARTERM HD fallaba) ----
    IFNDEF MARCO_SIN_FICHERO
MARCO_FICHERO:
    SIS D_FICHERO
    IFNDEF HD
    PUSH AF
    PUSH HL
    LD HL,marco_v_dibujo
    SIS V_DIBUJO
    SIS V_ACTIVA
    SIS V_REDIBUJA
    LD HL,0
    SIS V_DIBUJO
    POP HL
    POP AF
    ENDIF
    RET
    IFNDEF HD
marco_v_dibujo:             ; (IX = la ventana; 0, el escritorio)
    PUSH IX
    POP HL
    IFDEF APP_ACCESORIOS    ; (la de un accesorio, la vista previa: su
    LD A,SE_DIBUJA          ; módulo; si no, saldría con lo del programa)
    CALL ACC_EVENTO
    RET C
    ENDIF
    JR marco_dibuja_uno
    ENDIF
    ENDIF

; ---- Acabar (al volver al marco) ----
MARCO_SALIR:
    LD A,1
    LD (marco_salir),A
    RET

    IFDEF APP_MINI_MENU
; ---- «Minimizar», en un menú: uno sin ventana (ARTERM). El sistema pasa a
; DESK como por un hueco sin pintar (SIS_FONDO, bit 1: sis_eventos.asm); a la
; vuelta, su pantalla. Si DESK le pide que acabe (Cerrar, en la barra), fuera ----
ACC_MINIMIZA:
    LD A,2
    LD (SIS_FONDO),A
    SIS EV_MIRA
    PUSH AF
    CALL APP_VUELVE
    POP AF
    CP SE_CERRAR
    JP Z,APP_CERRAR
    RET
    ENDIF

    IFDEF BANCOS
; ---- Sin memoria para los bancos, o sin poder leerlos del .ARP: un aviso
; y fuera ----
MARCO_SIN_BANCOS:
    LD HL,txt_sin_bancos
    LD DE,marco_vale
    SIS D_AVISO
    JR marco_fin
marco_vale: DW bt_aceptar, 0
    ENDIF

; ---- Sin el sistema, o con uno más viejo: en el DOS ----
MARCO_SIN_SIS:
    LD DE,txt_marco_sin
    LD C,_STROUT
    CALL BDOS
    LD B,1
    LD C,_TERM
    JP BDOS

; Las teclas (SE_TECLA: C), como las de la base (cola.asm)
T_BS        EQU 8
T_TAB       EQU 9
T_ENTER     EQU 13
T_ESC       EQU 27
T_DERECHA   EQU 1Ch
T_IZQUIERDA EQU 1Dh
T_ARRIBA    EQU 1Eh
T_ABAJO     EQU 1Fh

marco_firma:    DB "SIS"
txt_marco_sin:  DB "ARDESK.SIS is missing.",13,10,"$"
marco_salir:    DB 0
    IFDEF APP_ACCESORIOS
    INCLUDE "acc_mod.inc"
    INCLUDE "acc_host.asm"  ; (los accesorios: abrirlos, sus eventos, cerrarlos)
    ENDIF
