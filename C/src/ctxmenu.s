;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; ctxmenu.s - AR_ContextMenu: un menú junto al puntero; lo elegido llega
;; como AR_EV_MENU.

        .module ar_ctxmenu
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
_AR_ContextMenu::
        pop     bc
        pop     hl
        push    hl
        push    bc
        SIS     SIS_M_CONTEXTUAL
        jp      _ar_result
