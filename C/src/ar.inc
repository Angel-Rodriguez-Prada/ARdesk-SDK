;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; ar.inc - Lo común de la librería: las llamadas al sistema (src/sis.inc) y
;; los números que usa. Los parámetros llegan siempre en la pila (sdcccall 0)
;; y lo que se devuelve va en L (un byte) o en HL. IX no se toca; el sistema
;; conserva IX e IY.

AR_ENTRY        = 0xC014

        .macro  SIS     n
        call    AR_ENTRY
        .db     n
        .endm

        .macro  CTL     n
        call    AR_ENTRY
        .db     87, n
        .endm

BDOS            = 0x0005
SIS_SALIR       = 1
SIS_P_ABRE      = 2
SIS_EV_SIGUIENTE = 5
SIS_EV_MIRA     = 6
SIS_D_AVISO     = 7
SIS_V_ABRE      = 39
SIS_V_TITULO    = 42
SIS_V_ESTADO    = 45
SIS_I_IDIOMA    = 54
SIS_V_QUITA     = 56
SIS_V_REDIBUJA  = 57
SIS_V_ACTIVA    = 59
SIS_V_MEDIDAS   = 67
SIS_V_DENTRO_EN = 88
CTL_MEDIDAS     = 19
CTL_DIBUJA      = 20

DO_FIN          = 0
DO_RECT         = 1
DO_MARCO        = 2
DO_RAYA         = 3
DO_TEXTO        = 4
SIS_T_ANCHO     = 8
SIS_EV_RATON    = 13
SIS_EV_TECLADO  = 14
SIS_D_TEXTO     = 15
SIS_M_CONTEXTUAL = 17
SIS_MEM_PIDE    = 18
SIS_MEM_DEVUELVE = 19
SIS_MEM_LIBRES  = 21
SIS_MEM_COPIA   = 22
SIS_F_ABRE      = 23
SIS_F_CREA      = 24
SIS_F_LEE       = 25
SIS_F_ESCRIBE   = 26
SIS_F_CIERRA    = 27
SIS_F_POSICION  = 28
SIS_F_BORRA     = 29
SIS_F_RENOMBRA  = 30
SIS_F_PRIMERO   = 31
SIS_F_SIGUIENTE = 32
SIS_F_ERROR     = 33
SIS_F_RUTA_ARDESK = 34
SIS_C_HAY       = 35
SIS_C_PON       = 36
SIS_C_LEE       = 37
SIS_V_BOTONES   = 43
SIS_V_BARRAS    = 44
SIS_D_FICHERO   = 47
SIS_D_ACERCA    = 48
SIS_V_MENUS     = 81
SIS_D_DIALOGO   = 82
SIS_D_GUARDAR   = 83
SIS_IMP         = 86
SIS_ESPERA      = 94
CTL_LISTA_DIBUJA = 1
CTL_LISTA_FILAS = 2
CTL_LISTA_VE    = 3
CTL_LISTA_CLIC  = 4
CTL_LISTA_TECLA = 5
CTL_LISTA_IMAGEN = 6
CTL_PEST_DIBUJA = 7
CTL_PEST_CLIC   = 8
CTL_PEST_ELIGE  = 9
CTL_FORM_DIBUJA = 12
CTL_FORM_UNO    = 13
CTL_FORM_FOCO   = 14
CTL_FORM_GRIS   = 15
CTL_FORM_CLIC   = 16
CTL_FORM_TECLA  = 17
CTL_FORM_ELEGIDO = 18
DO_ELIPSE       = 10

EV_KEY          = 1             ; (los eventos del sistema, y dónde está cada
                                ; cosa en AR_Event)
EV_CLICK        = 2
EV_FRAME        = 4
EV_MENU         = 5
EVO_CODE        = 1
EVO_VALUE       = 2
EVO_SCREEN_X    = 9
CTL_VRAM        = 39
DO_MUEVE        = 5
DO_IMAGEN       = 8
DO_FIGURA       = 11
DO_FIJA         = 12
VR_PIDE         = 0
VR_SUELTA       = 1
VR_ESCRIBE      = 2
VR_LEE          = 3
VR_DESTINO      = 4
VR_FICHERO      = 5
VR_MIDE         = 6
VR_PUNTO        = 7
VR_PINTA        = 8

;; Solo la HD (la clásica: carry y E_SERVICIO)
SIS_ARRASTRA    = 91
SIS_P_TEXTO     = 92
SIS_T_ANCHOS    = 93
CTL_LETRAS      = 38
CTL_PALETA      = 98
DO_ICONO        = 6
DO_LETRAS       = 7
DO_CAJAS        = 9
VR_FIGURAS      = 9
E_SERVICIO      = 1

EV_RIGHT_CLICK  = 3
EV_CLOSE        = 6
EV_BUTTON       = 7
EV_SCROLL       = 8
EV_RESIZE       = 9
EV_DRAW         = 10
EV_RETURN       = 13            ; (la clásica: vuelve de estar minimizado)
SIS_RELOJ       = 0xC0E1        ; (no 0: la barra de arriba es la de ARdesk, la de
                                ; un programa de ventana)
EVO_WINDOW      = 4
EVO_X           = 5
EVO_Y           = 7
EVO_SCREEN_Y    = 11
EVO_SIZE        = 13
WINDOWS         = 9             ; (las hay de la 1 a la 8)

W_TITLE         = 0             ; (AR_Window)
W_WIDTH         = 2
W_HEIGHT        = 4
W_X             = 6
W_Y             = 8
W_DRAW          = 10
W_CLICK         = 12
W_RIGHT         = 14
W_KEY           = 16
W_FRAME         = 18
W_SCROLL        = 20
W_CLOSE         = 22
W_RESTORE       = 24
W_BUTTONS       = 26
W_MENUS         = 28
W_FORM          = 30
W_LIST          = 32
W_TABS          = 34
W_STATUS        = 36
W_PARTS         = 38
W_BACKGROUND    = 39
W_MIN           = 40            ; lo mínimo (4) y las barras (12)
SIS_V_DIBUJO    = 69

SIS_MOD_CARGA   = 49
SIS_MOD_LLAMA   = 50
SIS_MOD_SUELTA  = 51
SIS_MOD_DONDE   = 61
SIS_HISTORIA    = 84
CTL_CURSOR      = 22
SIS_MAP_RUT     = 0xC0F4        ; (DW: las rutinas del mapper)
E_MEMORY        = 2             ; (AR_ERR_*)
E_FILE          = 3
E_NET           = 10
E_HOST          = 11
E_CLOSED        = 12
PATH_MAX        = 80

TR_WINDOW       = 0             ; (trhook.s)
TR_WORD         = 1
TR_BUTTONS      = 2
TR_MENUS        = 3
TR_ITEMS        = 4
TR_TEXT         = 5
TR_POINTERS     = 6
TR_DIALOG       = 7

