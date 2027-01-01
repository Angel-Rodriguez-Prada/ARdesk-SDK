;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; ctxmenu.s - AR_ContextMenu: un menú junto al puntero; lo elegido llega
;; como un menú de la ventana.

        .module ar_ctxmenu
        .include "ar.inc"
        .globl  _ar_result, _ar_tr

        .area   _CODE
_AR_ContextMenu::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      a, #TR_ITEMS
        call    _ar_tr
        SIS     SIS_M_CONTEXTUAL
        jp      _ar_result
