; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; app_sis.asm - Lo que las aplicaciones de antes usaban de la base, hecho
; sobre el sistema (SIS: sis.inc; docs/sistema-ardesk.md, paso 6), para
; pasarlas sin cambiar todo su código: los recursos (ficheros de la carpeta
; de ARdesk: RECURSO_*), los avisos (ALERTA, ALERTA_TEXTO, AL_TEXTO), la
; memoria (MEM_*) y salir con un error (SYS_ERROR). Con los mismos nombres
; y la misma forma que en la base (recursos.asm, alerta.asm, memoria.asm).
;
; La aplicación define AL_LIBRE_MAX (el campo de ALERTA_TEXTO) y tiene en
; sus textos bt_aceptar y bt_cancelar. Lo que se le pasa al sistema (los
; textos de los avisos, al_libre, ruta_buf), en las páginas 0, 2 o 3. Se incluye
; detrás de quien la usa: lo que no se usa no se pone (IFUSED). Quien las
; llama desde un MODULE (sjasmplus apunta «b1.ALERTA», e IFUSED ALERTA no lo
; ve) define antes APP_SIS_TODO: van todas.
; ============================================================
    IFDEF APP_SIS_TODO
    ASSERT ALERTA + ALERTA_TEXTO + AL_TEXTO + LR_COPIA + CADENA_IGUAL + txt_cambios2 + al_libre >= 0
    ENDIF

; ---- ruta_buf = la carpeta de ARdesk ("C:\ARDESK\"), ruta_fin = su final
; (SIS F_RUTA_ARDESK) ----
RUTA_PREPARA:
    LD DE,ruta_buf
    SIS F_RUTA_ARDESK
    LD HL,ruta_buf
.fin:
    LD A,(HL)
    OR A
    JR Z,.listo
    INC HL
    JR .fin
.listo:
    LD (ruta_fin),HL
    RET

; ---- ruta_buf = la carpeta de ARdesk + el nombre HL ----
RUTA_DESK:
    LD DE,(ruta_fin)
.copia:
    LD A,(HL)
    LD (DE),A
    INC HL
    INC DE
    OR A
    JR NZ,.copia
    RET

; ---- Abre el recurso de nombre HL (solo leer). Carry si no se puede ----
RECURSO_ABRE:
    CALL RUTA_DESK
    LD DE,ruta_buf
    LD A,1
    SIS F_ABRE
    RET C
    LD A,B
    LD (rec_h),A
    RET

; ---- Lee HL bytes en DE. Carry si falla o lee menos ----
RECURSO_LEE:
    PUSH HL
    LD A,(rec_h)
    LD B,A
    SIS F_LEE
    POP DE
    RET C
    OR A
    SBC HL,DE               ; ¿leídos = pedidos?
    RET Z
    SCF
    RET

RECURSO_CIERRA:
    LD A,(rec_h)
    LD B,A
    SIS F_CIERRA
    RET

; ---- Lee la cabecera de 16 bytes y comprueba la firma de 4 letras (DE).
; Carry si no se puede leer o la firma no coincide ----
RECURSO_CABECERA:
    PUSH DE
    LD DE,rec_cab
    LD HL,16
    CALL RECURSO_LEE
    POP DE
    RET C
    LD HL,rec_cab
    LD B,4
.firma:
    LD A,(DE)
    CP (HL)
    SCF
    RET NZ
    INC HL
    INC DE
    DJNZ .firma
    OR A
    RET

; ---- Crea (o vacía) el fichero ruta_buf: B = su número; NZ si no se
; puede ----
    IFUSED CREA_RUTA
CREA_RUTA:
    LD DE,ruta_buf
    SIS F_CREA
    LD A,0
    RET NC
    INC A
    RET
    ENDIF

; ---- Un aviso: HL = el texto, DE = los botones -> A = el elegido ----
    IFUSED ALERTA
ALERTA:
    SIS D_AVISO
    RET
    ENDIF

; ---- Un aviso con un campo (al_libre: lo que se propone, y lo escrito;
; AL_LIBRE_MAX letras). Z si se acepta y no está vacío ----
    IFUSED ALERTA_TEXTO
ALERTA_TEXTO:
    LD (at_aviso+DT_TEXTO),HL
    LD HL,at_aviso
    SIS D_TEXTO
    OR A
    RET NZ                  ; Cancelar
    LD A,(al_libre)
    CP 1                    ; (vacío: NZ)
    CCF
    SBC A,A
    INC A
    RET
at_aviso:   DW 0, at_botones, al_libre
            DB AL_LIBRE_MAX, DT_LIBRE
    ENDIF
    IFUSED at_botones
at_botones: DW bt_aceptar, bt_cancelar, 0
    ENDIF
botones_nombre EQU at_botones    ; (Aceptar, Cancelar)
botones_aceptar: DW bt_aceptar, 0
    IFUSED txt_cambios2
txt_cambios2:   DB ".",0       ; (detrás del nombre: "No se ha podido guardar X.")
    ENDIF

; ---- Mensajes con un nombre: al_texto = HL + DE + BC; HL = al_texto ----
    IFUSED AL_TEXTO
AL_TEXTO:
    PUSH BC
    PUSH DE
    LD DE,al_texto
    CALL LR_COPIA
    POP HL
    CALL LR_COPIA
    POP HL
    CALL LR_COPIA
    XOR A
    LD (DE),A
    LD HL,al_texto
    RET
    ENDIF
; Copia la cadena HL (sin el 0) en DE; DE queda detrás
    IFUSED LR_COPIA
LR_COPIA:
    LD A,(HL)
    OR A
    RET Z
    LD (DE),A
    INC HL
    INC DE
    JR LR_COPIA
    ENDIF

; Z si las cadenas acabadas en 0 de HL y DE son iguales
    IFUSED CADENA_IGUAL
CADENA_IGUAL:
    LD A,(DE)
    CP (HL)
    RET NZ
    OR A
    RET Z
    INC HL
    INC DE
    JR CADENA_IGUAL
    ENDIF

; ---- No se puede seguir: el mensaje DE (acabado en 0), en un aviso, y
; fuera ----
SYS_ERROR:
    LD HL,al_texto
.letra:
    LD A,(DE)
    OR A
    JR Z,.fin
    LD (HL),A
    INC HL
    INC DE
    JR .letra
.fin:
    LD (HL),0
    LD HL,al_texto
    LD DE,botones_aceptar
    SIS D_AVISO
    SIS SALIR

; ---- La memoria (los segmentos del mapper principal: el slot, 0). Quien cambia la
; página 2 a menudo, las suyas, directamente (DEFINE APP_MEM_PROPIA: M7) ----
    IFNDEF APP_MEM_PROPIA
MEM_PIDE:                   ; A = un segmento nuevo; carry si no queda
    PUSH BC
    SIS MEM_PIDE
    POP BC
    RET
    IFUSED MEM_DEVUELVE
MEM_DEVUELVE:               ; el segmento A
    PUSH BC
    LD B,0
    SIS MEM_DEVUELVE
    POP BC
    RET
    ENDIF
MEM_TPA:                    ; el del TPA, en la página 2
    XOR A
MEM_VER:                    ; el segmento A en la página 2 (0: el del TPA)
    PUSH BC
    LD B,0
    SIS MEM_VER
    POP BC
    RET
    ENDIF

ruta_fin:   DW 0
rec_h:      DB 0
rec_cab:    DS 16
ruta_buf:   DS RUTA_MAX+14
    IFUSED al_libre
al_libre:   DS AL_LIBRE_MAX+1
    ENDIF
al_texto:   DS 128
