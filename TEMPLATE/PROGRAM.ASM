; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; PROGRAM.ASM - A template for an ARdesk program: the first program of the
; manual "Programming: getting started". A window with a menu, a button and a
; status line, which counts the clicks; it runs on ARdesk and on ARdesk HD.
; To make your own: copy this folder, change the name and the
; icon below, and write your program from "start:" on.
; Assemble it with ASSEMBLE.BAT (or assemble.sh): you get PROGRAM.ARP.
;
; The system names (SIS.INC) are in Spanish. The ones used here:
;   SIS P_ABRE       open the screen      SIS V_ABRE     open a window
;   SIS V_MENUS      set its menus        SIS V_ESTADO   set its status line
;   SIS EV_SIGUIENTE next event           SIS D_AVISO    show an alert
;   SIS SALIR        quit                 CTL MEDIDAS    get the sizes
;   CTL DIBUJA       draw a list of commands
;   SIS V_EN         which window is at a point
;   Events: SE_IMAGEN frame, SE_CERRAR close, SE_MENU menu, SE_BOTON button,
;           SE_CLIC click, SE_DIBUJA redraw, SE_TAMANO resized, SE_TECLA key
;   Drawing: DO_RECT filled box, DO_MARCO frame, DO_TEXTO text, DO_FIN end;
;           DT_NEGRITA bold; CO_NEGRO black; PC_VENTANA the window
;           background, PC_MARCO the frame colour

    INCLUDE "defs.asm"          ; (BDOS, _STROUT, _TERM)
    INCLUDE "sis.inc"           ; the system calls
    INCLUDE "arp.inc"           ; the .ARP header

; The header: the name (12 letters at most) and the flags (F_SIS: an
; ARdesk program; F_HD: for ARdesk HD too)
    ARP_CABECERA "Example", F_SIS+F_HD

; The icon: 20 rows of 32 dots (. transparent, # black, o white,
; + grey)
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

    ORG 0100h                   ; (the program, after the header)

; The parts of a window (VP_*), the same on ARdesk and ARdesk HD
WIN_PARTS   EQU 1 + 2 + 16 + 64 ; buttons, status, movable, menus

start:
    LD HL,SIS_BLOQUE            ; is the system there? "SIS" and its version
    LD DE,signature
    LD B,3
.check:
    LD A,(DE)
    CP (HL)
    JP NZ,no_system
    INC HL
    INC DE
    DJNZ .check
    LD A,(HL)
    CP 8                        ; (the interface version needed)
    JP C,no_system
    LD A,(SIS_SEG)
    OR A
    JP Z,no_system
    SIS P_ABRE                  ; the screen, the mouse and the keyboard
    LD DE,sizes                 ; classic (512 x 212) or HD (640 x 480)?
    CTL MEDIDAS
    LD HL,(sizes+MD_PANT_H)
    LD A,H
    OR A                        ; (more than 255 lines: the HD)
    LD HL,window_classic
    JR Z,.open
    LD HL,window_hd
.open:
    LD DE,window                ; the copy: the system fills it in
    SIS V_ABRE
    JR C,finish
    LD HL,window
    LD DE,menus
    SIS V_MENUS
    CALL draw

loop:
    SIS EV_SIGUIENTE            ; A = the event
    CP SE_IMAGEN                ; (a frame with nothing to do: the usual case)
    JR Z,loop
    CP SE_CERRAR
    JR Z,finish
    CP SE_MENU
    JR Z,.action
    CP SE_BOTON
    JR Z,.action
    CP SE_CLIC
    JR Z,.click
    CP SE_DIBUJA
    JR Z,.redraw
    CP SE_TAMANO
    JR Z,.redraw
    CP SE_TECLA
    JR NZ,loop
    LD A,C                      ; the key
    CP 27
    JR Z,finish
    JR loop
.click:
    SIS V_EN                    ; in the window? (HL = 0: outside)
    LD A,H
    OR L
    JR Z,loop
    LD A,(digit)                ; from 0 to 9
    INC A
    CP '9'+1
    JR C,.store
    LD A,'0'
.store:
    LD (digit),A
.redraw:
    CALL draw
    JR loop
.action:                        ; HL = the action of the menu or the button
    LD DE,loop
    PUSH DE
    JP (HL)

ac_greet:
    LD HL,txt_hello
    LD DE,buttons_ok
    SIS D_AVISO
    RET
ac_quit:
    POP HL                      ; (the return address to the loop)
finish:
    SIS SALIR                   ; to DESK or to DOS: it does not return

draw:
    LD HL,commands
    CTL DIBUJA
    LD HL,txt_status
    SIS V_ESTADO
    RET

no_system:
    LD DE,txt_none
    LD C,_STROUT
    CALL BDOS
    LD B,1
    LD C,_TERM
    JP BDOS

; ---- The data: in any page ----
signature:      DB "SIS"
txt_none:       DB "ARdesk 2.0 is needed",13,10,"$"

; The window: y and height are DB on the classic one and DW on the HD
window_classic:
    DW 96                       ; x (a multiple of 4)
    DB 36                       ; y
    DW 320                      ; width
    DB 140                      ; height
    DW txt_title
    DB WIN_PARTS
    DW buttons
    DW 0                        ; (the minimum size: it cannot be resized)
    DB 0
    DS 13                       ; (the scroll bars, 0, and its number)
window_hd:
    DW 160                      ; x (a multiple of 8)
    DW 170
    DW 320
    DW 140
    DW txt_title
    DB WIN_PARTS
    DW buttons
    DW 0, 0
    DS 13
window:         DS 30           ; the copy (27 on the classic one, 30 on the HD)

menus:
    DB 1                        ; one menu
    DW txt_file, 16, options    ; its title, its x and its options
options:                        ; text, shortcut, action, condition
    DW txt_greet, 0, ac_greet, 0
    DW 1, 0, 0, 0               ; a separator
    DW txt_quit, txt_esc, ac_quit, 0
    DW 0
buttons:
    DW txt_greet, ac_greet
    DW 0
buttons_ok:
    DW txt_ok, 0

; The contents: x and y, from the inner corner of the window
commands:
    DB DO_RECT, PC_VENTANA
    DW 0, 0, 640, 480           ; (anything outside is clipped)
    DB DO_MARCO, PC_MARCO
    DW 8, 6, 200, 30
    DB DO_TEXTO, CO_NEGRO, PC_VENTANA, DT_NEGRITA
    DW 16, 16
    DB "Clicks: "
digit:
    DB "0",0
    DB DO_FIN

txt_title:      DB "Example",0
txt_file:       DB "File",0
txt_greet:      DB "Say hello",0
txt_quit:       DB "Quit",0
txt_esc:        DB "ESC",0
txt_ok:         DB "OK",0
txt_hello:      DB "Hello from an ARdesk program.",0
txt_status:     DB "Click in the window",0
sizes:          DS MD_TAM
