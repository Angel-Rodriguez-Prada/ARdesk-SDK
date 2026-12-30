; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; banco_init.asm - BANCOS_CARGA (banco.asm): al arrancar, los bancos, del
; .ARP. Va detrás del programa (app_fin.asm, como idioma_init.asm): solo
; se usa una vez, antes de cargar la letra.
;
; El 0, a la página 1 del TPA (en BANCO_DIR); los demás, cada uno a un
; segmento nuevo (en su BANCO_DIR, por la página 2). Se leen del .ARP
; (APP_RUTA_ARP): van detrás del .COM, seguidos (tools/arp.py), y el .COM
; acaba en fin_com (en el .ARP, cada byte del .COM está en la misma
; posición que su dirección: 256 de cabecera y el .COM desde 0100h).
; Carry si no hay segmentos o no se puede leer.
;
; (De util-ardesk, lib/, commit 95e8880: desde la 2.0 es de la base.
; Necesita de la aplicación BANCO_N, BANCO_DIR, bancos_tab, fin_com,
; ovl_imagen, APP_RUTA_ARP y ar_ruta (la ruta de su .ARP) y FI_ABRE,
; FI_LEE, FI_CIERRA y fi_h (leer un fichero); de la base, MEM_PIDE,
; MEM_VER, MEM_TPA y mapper_rutinas.)
; ============================================================

    ASSERT ovl_imagen <= BANCO_DIR  ; (lo de arrancar no lo pisa el banco 0)
    ASSERT BANCO_N >= 1

BANCOS_CARGA:
    LD HL,(mapper_rutinas)  ; PUT_P1 +1Eh, GET_P1 +21h
    LD DE,1Eh
    ADD HL,DE
    LD (bk_put1+1),HL
    INC HL
    INC HL
    INC HL
    LD (bk_get1+1),HL
    CALL bk_get1
    LD (banco_seg),A        ; el 0: la página 1 del TPA
    XOR A
    LD (banco_actual),A
    IF BANCO_N > 1
    LD B,BANCO_N-1          ; los demás, un segmento cada uno
    LD HL,banco_seg+1
.pide:
    PUSH HL
    CALL MEM_PIDE
    POP HL
    RET C
    LD (HL),A
    INC HL
    DJNZ .pide
    ENDIF
    CALL APP_RUTA_ARP
    RET C
    LD DE,ar_ruta
    CALL FI_ABRE
    RET C
    LD A,(fi_h)             ; detrás del .COM
    LD B,A
    XOR A
    LD DE,0
    LD HL,fin_com
    LD C,_SEEK
    CALL BDOS
    OR A
    JR NZ,.mal
    LD (bi_k),A
.banco:
    LD A,(bi_k)             ; ¿quedan?
    CP BANCO_N
    JR NC,.hecho
    LD L,A                  ; bancos_tab + 2 k: cuánto
    LD H,0
    ADD HL,HL
    LD DE,bancos_tab
    ADD HL,DE
    LD A,(HL)
    INC HL
    LD H,(HL)
    LD L,A
    LD DE,BANCO_DIR         ; el 0, a la página 1 del TPA
    LD A,(bi_k)
    OR A
    JR Z,.lee
    LD C,A                  ; los demás, a su segmento, por la página 2
    LD B,0
    PUSH HL
    LD HL,banco_seg
    ADD HL,BC
    LD A,(HL)
    POP HL
    CALL MEM_VER
    LD DE,PAGINA2 + BANCO_DIR - 4000h
.lee:
    PUSH HL
    CALL FI_LEE
    POP DE
    JR NZ,.mal
    OR A                    ; ¿todo?
    SBC HL,DE
    JR NZ,.mal
    LD HL,bi_k
    INC (HL)
    JR .banco
.hecho:
    CALL FI_CIERRA
    CALL MEM_TPA
    OR A
    RET
.mal:
    CALL FI_CIERRA
    CALL MEM_TPA
    SCF
    RET

bi_k:       DB 0
