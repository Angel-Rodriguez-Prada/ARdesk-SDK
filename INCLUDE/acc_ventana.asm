; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; clasica/acc_ventana.asm - La ventana de un accesorio, en la clásica
; (base/acc_host.asm): el modelo VA_* (clasica/sis_pantalla.inc) para lo de
; dentro que pide el módulo; su copia, ah_copia (acc_host.asm: una por accesorio).
; - Lo de dentro de una ventana con solo la barra de título (VP_MOVER): x + 1,
;   y + VT_ALTO, ancho - 2, alto - VT_ALTO - 1; y las órdenes de dibujo
;   empiezan en la x de 4 en 4 (c3_origen: x + 4 con la x múltiplo de 4). Así,
;   el ancho = lo de dentro + 8 (redondeado a 4) y el alto = lo de dentro + 14.
; - En el centro, a lo ancho; a 40 puntos de arriba (una alta, más arriba:
;   que acabe en 204, como el Panel de control de DESK, en 22; y no
;   encima de la barra de menús: Impresoras, de 199, en 12).
; ============================================================

; ---- BC = el ancho, DE = el alto de lo de dentro; el título, en (ah_tit) ->
; abre la ventana (A = su número). Carry si no caben más ----
ACC_VENTANA:
    LD (acc_v_w),BC
    LD A,E
    LD (acc_v_h),A
    LD HL,acc_modelo        ; todo a 0
    LD DE,acc_modelo+1
    LD BC,VA_TAM-1
    LD (HL),0
    LDIR
    LD HL,(acc_v_w)         ; el ancho: + 8, redondeado a 4
    LD DE,8+3
    ADD HL,DE
    LD A,L
    AND 0FCh
    LD L,A
    LD (acc_modelo+VA_ANCHO),HL
    EX DE,HL                ; la x: (512 - ancho) / 2, de 4 en 4
    LD HL,512
    OR A
    SBC HL,DE
    SRL H
    RR L
    LD A,L
    AND 0FCh
    LD L,A
    LD (acc_modelo+VA_X),HL
    LD A,(acc_v_h)
    ADD A,14
    LD (acc_modelo+VA_ALTO),A
    LD B,A                  ; (la y: 40, o 204 - el alto; no encima de la
    LD A,204                ; barra de menús: 12, como Impresoras en DESK)
    SUB B
    CP 12
    JR NC,.bajo
    LD A,12
.bajo:
    CP 40
    JR C,.y
    LD A,40
.y:
    LD (acc_modelo+VA_Y),A
    LD HL,(ah_tit)
    LD (acc_modelo+VA_TITULO),HL
    LD A,VP_MOVER
    LD (acc_modelo+VA_PIEZAS),A
    LD HL,acc_modelo
    LD DE,(ah_copia)        ; (la del accesorio de ahora: acc_host.asm)
    SIS V_ABRE
    RET

acc_v_w:    DW 0
acc_v_h:    DB 0
acc_modelo: DS VA_TAM
