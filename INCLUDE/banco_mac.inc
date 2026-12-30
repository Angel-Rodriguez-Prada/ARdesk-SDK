; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; (De util-ardesk, lib/, commit 95e8880: desde la 2.0 es de la base.)
; Las macros de los bancos de código en la página 1 (banco.asm). Las
; incluye app_defs.asm.

; ---- Una entrada a la rutina de otro banco (en el núcleo, la página 0):
;   NOMBRE: LEJOS banco, rutina
; Se llama con CALL NOMBRE desde cualquier banco: pone el banco, llama a
; la rutina y repone el que estaba. Todos los registros pasan, a la ida y
; a la vuelta (también A y las banderas) ----
    MACRO LEJOS banco, rutina
    ASSERT banco < BANCO_N
    CALL BANCO_SALTA
    DB banco
    DW rutina
    ENDM

; ---- Un banco: su código, ensamblado en BANCO_DIR, va a su propio
; fichero (OUTPUT, en build/gen/<app>: banco0.bin, banco1.bin...), que
; tools/arp.py pone en el .ARP detrás del .COM, uno tras otro, en ese orden
; (compilar.sh corta el .COM en fin_com: con --raw, también le llegan). Así
; el .COM y los bancos juntos pueden pasar de 64 KB. BANCOS_CARGA los lee
; de ahí, seguidos (bancos_tab: DW lo que ocupa cada uno, por orden).
;   BANCO "banco1.bin" ... FIN_BANCO etiqueta_tam
; (Los parámetros, sin _: sjasmplus los cambia también dentro de los
; nombres con _.) ----
    MACRO BANCO fichero
    OUTPUT fichero
    ORG BANCO_DIR
    ENDM
    MACRO FIN_BANCO btam
btam EQU $ - BANCO_DIR
    ASSERT btam <= 8000h - BANCO_DIR
    OUTEND
    ENDM
