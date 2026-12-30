; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; banco.asm - Bancos de código en la página 1 (DEFINE BANCOS;
; docs/bancos-idiomas.md). En el núcleo (la página 0).
;
; - Un banco es un segmento con código ensamblado en BANCO_DIR (macros
;   BANCO / FIN_BANCO, banco_mac.inc) que se pone en la página 1 para
;   ejecutarlo: nada se copia al cambiar. El 0 es la página 1 del TPA (el
;   que queda al abortar: ARLANZA lo repone); los demás, segmentos pedidos
;   al arrancar (BANCOS_CARGA, banco_init.asm: del .ARP).
; - La zona común: de 4000h a BANCO_DIR (lo de la base que pasa de 4000h:
;   la letra, rx_buf, ap_li...) va igual en todos los bancos (BANCOS_COMUN,
;   tras cargar la letra). Lo de ahí que cambie es de cada banco: las
;   variables que comparten los bancos, en el núcleo.
; - Desde otro banco (o el núcleo), una rutina se llama por su entrada
;   LEJOS (banco_mac.inc): BANCO_SALTA pone su banco y repone el de antes.
;   Los ganchos que la base llama (VISTA_DIBUJA...) y las acciones de los
;   menús y los botones, en el núcleo o entradas LEJOS.
; - La aplicación pone BANCO_N y bancos_tab (DW lo que ocupa cada banco,
;   por orden; el 0, el primero). Cada banco va en su fichero (BANCO
;   "bancoN.bin": OUTPUT), y tools/arp.py los pone detrás del .COM.
;
; (De util-ardesk, lib/, commit 95e8880: desde la 2.0 es de la base.
; Necesita de la aplicación BANCO_N y BANCO_DIR; de la base, MEM_VER,
; MEM_TPA y SYS_ABORT.)
; ============================================================

; ---- Llamada a otro banco: CALL BANCO_SALTA / DB banco / DW rutina (la
; macro LEJOS). Conserva todos los registros ----
BANCO_SALTA:
    LD (bs_hl),HL
    POP HL                  ; los datos de detrás del CALL
    PUSH AF                 ; [AF][vuelta]
    LD A,(HL)               ; el banco
    INC HL
    PUSH DE
    LD E,(HL)               ; la rutina
    INC HL
    LD D,(HL)
    LD (bs_salto+1),DE
    POP DE
    LD H,A                  ; H = el nuevo, L = el de ahora
    LD A,(banco_actual)
    LD L,A
    LD A,H
    CALL BANCO_PON
    EX (SP),HL              ; [bancos][vuelta]; HL = AF
    PUSH HL
    LD HL,BANCO_VUELVE
    EX (SP),HL              ; [BANCO_VUELVE][bancos][vuelta]
    PUSH HL
    LD HL,(bs_hl)
    POP AF
bs_salto:
    JP 0                    ; (la rutina vuelve a BANCO_VUELVE)
BANCO_VUELVE:
    EX (SP),HL              ; HL = bancos; [HL][vuelta]
    PUSH AF
    LD A,L                  ; el de antes
    CALL BANCO_PON
    POP AF
    POP HL
    RET

; ---- Pone el banco A en la página 1 (si no está). Conserva todo menos AF ----
BANCO_PON:
    PUSH HL
    LD HL,banco_actual
    CP (HL)
    JR Z,.ya
    LD (HL),A
    LD HL,banco_seg
    ADD A,L
    LD L,A
    JR NC,.seg
    INC H
.seg:
    LD A,(HL)
    PUSH BC
    PUSH DE
    CALL bk_put1
    POP DE
    POP BC
.ya:
    POP HL
    RET

; ---- La rutina de abortar (_DEFAB, en vez de SYS_ABORT: la pone
; APP_ARRANCA tras BANCOS_CARGA): al terminar (también al salir: _TERM, y
; con CTRL+STOP), la página 1 del TPA, que con ARRUN (sin ARLANZA, que la
; repone) el DOS volvería con otro banco puesto y se colgaría. Y se quita:
; si no, se queda puesta y el DOS la llama luego, cuando ARRUN carga otro
; programa encima (con su banco_seg sin poner: el segmento 0 en la página
; 1, todo roto). Con .ABORT (un error de disco, que sigue detrás de la
; llamada al DOS), nada: el banco de antes ----
BANCO_ABORTA:
    CP 9Dh                  ; (.ABORT)
    JP Z,SYS_ABORT
    PUSH AF
    PUSH BC
    LD A,(banco_seg)
    CALL bk_put1
    XOR A
    LD (banco_actual),A
    LD DE,0                 ; (sin rutina de abortar, como hace ARLANZA)
    LD C,_DEFAB
    CALL BDOS
    POP BC
    POP AF
    JP SYS_ABORT

; ---- La zona común (4000h..BANCO_DIR, del banco 0) en los demás: tras
; cargar la letra ----
BANCOS_COMUN:
    IF BANCO_N > 1
    LD HL,BANCO_DIR-4000h   ; (BANCO_DIR, de app_fin.asm: aquí aún no se
    LD A,H                  ; sabe; sin zona común, nada)
    OR L
    RET Z
    LD B,BANCO_N-1
    LD HL,banco_seg+1
.banco:
    LD A,(HL)
    CALL MEM_VER
    PUSH HL
    PUSH BC
    LD HL,4000h
    LD DE,PAGINA2
    LD BC,BANCO_DIR-4000h
    LDIR
    POP BC
    POP HL
    INC HL
    DJNZ .banco
    JP MEM_TPA
    ELSE
    RET
    ENDIF

bk_put1:    JP 0            ; PUT_P1 y GET_P1 del mapper (BANCOS_CARGA)
bk_get1:    JP 0
bs_hl:      DW 0
banco_actual: DB 0          ; el que está en la página 1
banco_seg:  DS BANCO_N      ; el segmento de cada uno (el 0, el del TPA)
