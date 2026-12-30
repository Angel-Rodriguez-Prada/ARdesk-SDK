; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; banco_app.asm - Lo que banco_init.asm (BANCOS_CARGA) pide de la
; aplicación, para las de msx-desktop (las de util-ardesk lo tienen en su
; lib/: fichero.asm, idioma_init.asm): la ruta de su .ARP (APP_RUTA_ARP, en
; ar_ruta) y leer un fichero (FI_ABRE, FI_LEE, FI_CIERRA, fi_h).
;
; - La aplicación pone txt_app_arp: su .ARP desde la carpeta de DESK
;   ("INTERNET\ARWEB.ARP",0), y llama antes a RUTA_PREPARA (recursos.asm),
;   que deja en ruta_buf la carpeta de DESK (lanzada por ARLANZA: la
;   variable ARDESK; con ARRUN, la de ARRUN.COM).
; ============================================================

; ---- ar_ruta = la ruta del .ARP. (Sin carry: la carpeta siempre se sabe) ----
APP_RUTA_ARP:
    LD HL,txt_app_arp
    CALL RUTA_DESK
    OR A
    RET
ar_ruta     EQU ruta_buf

; ---- El DOS: A = 0 bien; si no, el error (y carry) ----
; Abre para leer el fichero DE
FI_ABRE:
    LD A,1                  ; (solo leer)
    LD C,_OPEN
    CALL BDOS
    OR A
    SCF
    RET NZ
    LD A,B
    LD (fi_h),A
    XOR A
    RET
; Lee HL bytes en DE: HL = los leídos (al final del fichero, 0, con A = C7h)
FI_LEE:
    LD A,(fi_h)
    LD B,A
    LD C,_READ
    CALL BDOS
    OR A
    RET Z
    CP 0C7h                 ; (.EOF: el final, no es error)
    SCF
    RET NZ
    LD HL,0
    OR A                    ; (sin carry; A = C7h)
    RET
FI_CIERRA:
    LD A,(fi_h)
    LD B,A
    LD C,_CLOSE
    CALL BDOS
    OR A
    RET Z
    SCF
    RET

fi_h:       DB 0FFh
