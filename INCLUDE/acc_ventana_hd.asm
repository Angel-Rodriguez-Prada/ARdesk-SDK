; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; hd/acc_ventana_hd.asm - La ventana de un accesorio, en la HD (base/acc_host.asm;
; docs/accesorios.md): el modelo VA_* de la HD (hd_ventana.inc) para lo de
; dentro que pide el módulo; su copia, ah_copia (acc_host.asm: una por accesorio).
; - Lo de dentro de una ventana con su barra de título (VP_MOVER): x + 1,
;   y + VT_ALTO, ancho - 2, alto - VT_ALTO - 1. Así, el ancho = lo de dentro
;   + 2 y el alto = lo de dentro + VT_ALTO + 1.
; - En el centro de la pantalla, a lo ancho y a lo alto (debajo de la barra
;   de menús).
; - Con acc_sitio (DESK.EST: desk_estado.asm), en el sitio que dice (x, y).
; ============================================================

; ---- BC = el ancho, DE = el alto de lo de dentro; el título, en (ah_tit) ->
; abre la ventana. Carry si no caben más ----
ACC_VENTANA:
    PUSH DE
    PUSH BC
    LD HL,acc_modelo        ; todo a 0
    LD DE,acc_modelo+1
    LD BC,VA_TAM-1
    LD (HL),0
    LDIR
    POP HL                  ; el ancho: + 2
    INC HL
    INC HL
    LD (acc_modelo+VA_ANCHO),HL
    EX DE,HL                ; la x: (PANT_ANCHO - ancho) / 2
    LD HL,PANT_ANCHO
    OR A
    SBC HL,DE
    SRL H
    RR L
    LD (acc_modelo+VA_X),HL
    POP HL                  ; el alto: + VT_ALTO + 1
    LD DE,VT_ALTO+1
    ADD HL,DE
    LD (acc_modelo+VA_ALTO),HL
    EX DE,HL                ; la y: (PANT_ALTO - alto) / 2, debajo de los
    LD HL,PANT_ALTO         ; menús
    OR A
    SBC HL,DE
    SRL H
    RR L
    LD DE,MENU_ALTO
    OR A
    SBC HL,DE
    ADD HL,DE
    JR NC,.y
    EX DE,HL
.y:
    LD (acc_modelo+VA_Y),HL
    LD HL,(acc_sitio)       ; (de DESK.EST: donde estaba)
    LD A,H
    OR L
    JR Z,.titulo
    LD DE,acc_modelo+VA_X
    LD BC,4
    LDIR
.titulo:
    LD HL,(ah_tit)
    LD (acc_modelo+VA_TITULO),HL
    LD A,VP_MOVER
    LD (acc_modelo+VA_PIEZAS),A
    LD HL,acc_modelo
    LD DE,(ah_copia)        ; (la del accesorio de ahora: acc_host.asm)
    SIS V_ABRE              ; (lo de dentro lo pide acc_host: AC_DIBUJA)
    RET

acc_sitio:  DW 0            ; (0: en el centro; si no, x e y)
acc_modelo: DS VA_TAM
