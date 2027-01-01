; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; defs.asm - Constantes del sistema (ver docs/referencia-msx2.md)
; ============================================================

; ---- DOS (página 0 del TPA) ----
BDOS        EQU 0005h

RDSLT       EQU 000Ch       ; deja DI
FNKSTR      EQU 0F87Fh      ; textos de las teclas de función (16 x 10)
INIFNK      EQU 003Eh       ; BIOS: teclas de función como al encender
MODE        EQU 0FAFCh      ; bits 1-2: VRAM (00 16 KB, 01 64 KB, 10 128 KB: TH 2, tabla 2.22)
DPBTBL      EQU 0F355h      ; punteros al DPB de cada unidad (x8)
DRVTBL      EQU 0FB21h      ; interfaces de disco: unidades y slot, x4
CALSLT      EQU 001Ch       ; puede dejar DI (el TH 5b dice las dos cosas): EI

; Funciones del DOS
_STROUT     EQU 09h
_LOGIN      EQU 18h
_SETDTA     EQU 1Ah
_ALLOC      EQU 1Bh
_WRABS      EQU 30h
_DPARM      EQU 31h
_FFIRST     EQU 40h
_FNEXT      EQU 41h
_OPEN       EQU 43h
_CREATE     EQU 44h
_CLOSE      EQU 45h
_READ       EQU 48h
_WRITE      EQU 49h
_SEEK       EQU 4Ah
_FLUSH      EQU 5Fh
_TERM       EQU 62h
_DEFAB      EQU 63h
_DEFER      EQU 64h
_GENV       EQU 6Bh
_SENV       EQU 6Ch
_RDDRV      EQU 73h         ; (Nextor: sectores de una unidad, de 32 bits)
_DELETE     EQU 4Dh
_GDRVR      EQU 78h         ; (Nextor)
_GDLI       EQU 79h         ; (Nextor)
_PSOPS      EQU 80h         ; (Nextor 3: su almacén fijo, _NEXTOR.PSF)
_CDRVR      EQU 7Bh         ; (Nextor)
_GDATE      EQU 2Ah         ; HL = año, D = mes, E = día
_SDATE      EQU 2Bh
_GTIME      EQU 2Ch         ; H = hora, L = minutos, D = segundos
_STIME      EQU 2Dh
_RENAME     EQU 4Eh
_EXPLAIN    EQU 66h
_CURDRV     EQU 19h         ; unidad actual (0 = A:)
_MAPDRV     EQU 7Ch         ; Nextor 2.1: asignar una unidad (montar)
_MOVE       EQU 4Fh
_ATTR       EQU 50h
_DOSVER     EQU 6Fh

; ---- BIOS (ROM principal; siempre por CALSLT desde DOS) ----
CGTABL      EQU 0004h       ; puntero a la fuente de la ROM
MSXVER      EQU 002Dh       ; 0 = MSX1, 1 = MSX2, ...
CHGMOD      EQU 005Fh
INIPLT      EQU 0141h       ; (de la sub-ROM: EXBRSA) los 16 colores del MSX2
CLS         EQU 00C3h       ; (borra la pantalla: con Z)
GTTRIG      EQU 00D8h
GTPAD       EQU 00DBh
SNSMAT      EQU 0141h       ; modifica C
KILBUF      EQU 0156h       ; vacía el búfer de teclado
LPTOUT      EQU 00A5h       ; A a la impresora (carry: cortado)
LPTSTT      EQU 00A8h       ; A = 255 (NZ): la impresora está lista

; ---- Variables del sistema (página 3) ----
PUTPNT      EQU 0F3F8h      ; búfer de teclado: siguiente posición a escribir
GETPNT      EQU 0F3FAh      ; búfer de teclado: siguiente posición a leer
KEYBUF      EQU 0FBF0h      ; búfer de teclado (40 bytes)
KEYBUF_FIN  EQU KEYBUF+40
    IFNDEF EN_V9968         ; (arpaint/ap_v9968.inc)
RG9SAV      EQU 0FFE8h      ; copia de R#9 de la BIOS (NT: 50/60 Hz)
    ENDIF
RG18SAV     EQU 0FFF1h      ; y de R#18 (el centrado: SET ADJUST)
H_TIMI      EQU 0FD9Fh      ; el gancho de la interrupción del reloj
JIFFY       EQU 0FC9Eh      ; +1 en cada interrupción de VBLANK
CSRSW       EQU 0FCA9h      ; 0 = cursor de texto oculto
EXPTBL      EQU 0FCC1h      ; slot de la BIOS principal
EXBRSA      EQU 0FAF8h      ; slot de la sub-ROM
EXTBIO      EQU 0FFCAh

; (Lo de la pantalla de 512x212 (los puertos del VDP, la VRAM de SCREEN 6, los
; colores, MENU_ALTO): clasica/pantalla_defs.inc, que incluye detrás quien
; dibuja. La base no: docs/orden-codigo.md)

; ---- Teclado (SNSMAT, bit a 0 = pulsada) ----
FILA_CURSOR EQU 8           ; b7 dcha, b6 abajo, b5 arriba, b4 izda, b0 espacio
FILA_ESC    EQU 7           ; b6 SELECT, b2 ESC

; Rutas de fichero ("C:\CARPETA\NOMBRE.TXT"), como mucho, con el 0
RUTA_MAX    EQU 64
CFG_POS_IDIOMA EQU 10      ; cfg_idioma en DESK.CFG: tras la cabecera
IDIOMAS_MAX EQU 12          ; (idioma.asm: en la lista de DESK; config.asm; fase 3
                            ; de docs/estudio-idiomas.md: 9 idiomas, sitio para 12)
                            ; (4) y 10 ajustes (ARPAINT lo lee solo)
