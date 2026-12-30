; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; banco_marco.asm - Los bancos de código en la página 1 (banco.asm) en una
; aplicación del marco del sistema (marco.asm), solo con el sistema (para
; las de util-ardesk: ARhtml; docs/pasar-a-2-0.md). Ejemplo y prueba:
; src/pruebas/banpru.asm, pruebas/bancos_marco.tcl.
;
; La aplicación:
; - DEFINE BANCOS antes de incluir marco.asm (el marco carga los bancos al
;   arrancar, BANCOS_CARGA y BANCOS_COMUN, tras SIS P_ABRE y antes de
;   APP_INICIO; y pone el banco 0 antes de SIS SALIR);
; - INCLUDE "banco_mac.inc" (las macros BANCO, FIN_BANCO y LEJOS) y, en el
;   núcleo (por debajo de 4000h), este fichero y app_sis.asm (MEM_PIDE,
;   MEM_VER, MEM_TPA, RUTA_PREPARA, RUTA_DESK y ruta_buf: con su
;   AL_LIBRE_MAX, bt_aceptar y bt_cancelar);
; - BANCO_N, BANCO_DIR (lo de 4000h a BANCO_DIR, igual en todos los
;   bancos: BANCOS_COMUN), bancos_tab (DW lo que ocupa cada banco),
;   fin_com (el final del .COM, antes de los bancos), txt_app_arp (su .ARP
;   desde la carpeta de ARdesk: "UTILIDAD\X.ARP",0) y txt_sin_bancos (el
;   aviso si no hay memoria o no se puede leer el .ARP).
;
; Lo que hace el sistema por los bancos:
; - SIS_ENTRA guarda la página 1 que hay al llamar y la repone al volver:
;   se le puede llamar desde cualquier banco.
; - Las condiciones de los menús (sis_gancho) van con la página 1 que había
;   en la última llamada al sistema (s_app1): el banco de ese momento.
;   Como dice banco.asm: las condiciones, en el núcleo o por LEJOS.
; - Los segmentos de SIS MEM_PIDE son del mapper principal (SG_PIDE), los
;   que se pueden poner en la página 1.
; ============================================================

    IFNDEF PAGINA2
PAGINA2     EQU 8000h
    ENDIF
mapper_rutinas EQU SIS_MAP_RUT  ; (las rutinas del mapper del DOS: banco_init.asm)

; (banco.asm, BANCO_ABORTA: no se usa con el marco, que no la pone como
; rutina de abortar: la del sistema, sis_aborta, sigue)
SYS_ABORT:
    RET

    INCLUDE "banco.asm"
    INCLUDE "banco_init.asm"
    INCLUDE "banco_app.asm"
