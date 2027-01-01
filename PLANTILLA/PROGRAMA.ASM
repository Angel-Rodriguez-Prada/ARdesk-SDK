; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; PROGRAMA.ASM - La plantilla de un programa para ARdesk: el primer programa
; del manual «Programación: empezar». Una ventana con un menú, un botón y
; una línea de estado, que cuenta los clics; vale para ARdesk y ARdesk HD.
; Para hacer uno propio: copie esta carpeta, cambie el nombre y el icono de
; abajo, y escriba el programa desde «empieza:».
; Se ensambla con ENSAMBLA.BAT (o ensambla.sh): sale PROGRAMA.ARP.

    INCLUDE "defs.asm"          ; (BDOS, _STROUT, _TERM)
    INCLUDE "sis.inc"           ; las llamadas al sistema
    INCLUDE "arp.inc"           ; la cabecera .ARP

; La cabecera: el nombre (12 letras como mucho) y las banderas (F_SIS:
; un programa de ARdesk; F_HD: también para ARdesk HD)
    ARP_CABECERA "Ejemplo", F_SIS+F_HD

; El icono: 20 filas de 32 puntos (. transparente, # negro, o blanco,
; + gris)
    LUA ALLPASS
    icono {
    "................................",
    "................................",
    "................................",
    ".ooooooooooooooooooooooooooooo..",
    "o#############################o.",
    "o#++++++++++++++++#########++##o",
    "o#+++++++++++++++++++++++++++##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#o##o##o##o##o##o##o##o##ooo##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#oo##o##o##o##o##o##o##o##oo##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#ooo##o##o##o##o##o##o##o##o##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#ooooooo############ooo###oo##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o##############################o",
    ".o#############################o",
    "..ooooooooooooooooooooooooooooo.",
    "................................",
    }
    ENDLUA

    ORG 0100h                   ; (el programa, detrás de la cabecera)

; Las piezas de una ventana (VP_*), iguales en las dos familias
GP_PIEZAS   EQU 1 + 2 + 16 + 64     ; botones, estado, moverla, menús

empieza:
    LD HL,SIS_BLOQUE            ; ¿está el sistema? "SIS" y su versión
    LD DE,firma
    LD B,3
.firma:
    LD A,(DE)
    CP (HL)
    JP NZ,sin_sistema
    INC HL
    INC DE
    DJNZ .firma
    LD A,(HL)
    CP 8                        ; (la interfaz que se necesita)
    JP C,sin_sistema
    LD A,(SIS_SEG)
    OR A
    JP Z,sin_sistema
    SIS P_ABRE                  ; la pantalla, el ratón y el teclado
    LD DE,medidas               ; ¿la clásica (512 x 212) o la HD (640 x 480)?
    CTL MEDIDAS
    LD HL,(medidas+MD_PANT_H)
    LD A,H
    OR A                        ; (más de 255 líneas: la HD)
    LD HL,ventana_clasica
    JR Z,.abre
    LD HL,ventana_hd
.abre:
    LD DE,ventana               ; la copia: la pone el sistema
    SIS V_ABRE
    JR C,acaba
    LD HL,ventana
    LD DE,menus
    SIS V_MENUS
    CALL dibuja

bucle:
    SIS EV_SIGUIENTE            ; A = el evento
    CP SE_IMAGEN                ; (una imagen sin nada: lo más frecuente)
    JR Z,bucle
    CP SE_CERRAR
    JR Z,acaba
    CP SE_MENU
    JR Z,.accion
    CP SE_BOTON
    JR Z,.accion
    CP SE_CLIC
    JR Z,.clic
    CP SE_DIBUJA
    JR Z,.dibuja
    CP SE_TAMANO
    JR Z,.dibuja
    CP SE_TECLA
    JR NZ,bucle
    LD A,C                      ; la tecla
    CP 27
    JR Z,acaba
    JR bucle
.clic:
    SIS V_EN                    ; ¿en la ventana? (HL = 0: fuera)
    LD A,H
    OR L
    JR Z,bucle
    LD A,(cifra)                ; de 0 a 9
    INC A
    CP '9'+1
    JR C,.pon
    LD A,'0'
.pon:
    LD (cifra),A
.dibuja:
    CALL dibuja
    JR bucle
.accion:                        ; HL = la acción del menú o del botón
    LD DE,bucle
    PUSH DE
    JP (HL)

ac_saluda:
    LD HL,txt_hola
    LD DE,botones_vale
    SIS D_AVISO
    RET
ac_salir:
    POP HL                      ; (la vuelta al bucle)
acaba:
    SIS SALIR                   ; a DESK o al DOS: no vuelve

dibuja:
    LD HL,ordenes
    CTL DIBUJA
    LD HL,txt_estado
    SIS V_ESTADO
    RET

sin_sistema:
    LD DE,txt_sin
    LD C,_STROUT
    CALL BDOS
    LD B,1
    LD C,_TERM
    JP BDOS

; ---- Los datos: en cualquier página ----
firma:      DB "SIS"
txt_sin:    DB "Hace falta ARdesk 2.0",13,10,"$"

; La ventana: la y y el alto, DB en la clásica y DW en la HD
ventana_clasica:
    DW 96                       ; x (de 4 en 4)
    DB 36                       ; y
    DW 320                      ; ancho
    DB 140                      ; alto
    DW txt_titulo
    DB GP_PIEZAS
    DW botones
    DW 0                        ; (lo mínimo: no cambia de tamaño)
    DB 0
    DS 13                       ; (las barras, a 0, y su número)
ventana_hd:
    DW 160                      ; x (de 8 en 8)
    DW 170
    DW 320
    DW 140
    DW txt_titulo
    DB GP_PIEZAS
    DW botones
    DW 0, 0
    DS 13
ventana:    DS 30               ; la copia (27 en la clásica, 30 en la HD)

menus:
    DB 1                        ; un menú
    DW txt_archivo, 16, opciones ; su título, su x y sus opciones
opciones:                       ; texto, atajo, acción, condición
    DW txt_saludar, 0, ac_saluda, 0
    DW 1, 0, 0, 0               ; una raya
    DW txt_salir, txt_esc, ac_salir, 0
    DW 0
botones:
    DW txt_saludar, ac_saluda
    DW 0
botones_vale:
    DW txt_vale, 0

; Lo de dentro: x e y, desde la esquina de dentro de la ventana
ordenes:
    DB DO_RECT, PC_VENTANA
    DW 0, 0, 640, 480           ; (lo que sobra, recortado)
    DB DO_MARCO, PC_MARCO
    DW 8, 6, 200, 30
    DB DO_TEXTO, CO_NEGRO, PC_VENTANA, DT_NEGRITA
    DW 16, 16
    DB "Clics: "
cifra:
    DB "0",0
    DB DO_FIN

txt_titulo:  DB "Ejemplo",0
txt_archivo: DB "Archivo",0
txt_saludar: DB "Saludar",0
txt_salir:   DB "Salir",0
txt_esc:     DB "ESC",0
txt_vale:    DB "Aceptar",0
txt_hola:    DB "Hola desde un programa de ARdesk.",0
txt_estado:  DB "Haga clic en la ventana",0
medidas:     DS MD_TAM
