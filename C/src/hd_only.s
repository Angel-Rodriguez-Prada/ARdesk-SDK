;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; hd_only.s - Lo primero de cada función que solo tiene la HD: en la clásica
;; no sigue, y quien la ha llamado recibe AR_ERR_SERVICE.

        .module ar_hd_only
        .include "ar.inc"
        .globl  _ar_result, _AR_screen

        .area   _CODE
_ar_hd_only::                           ; (cambia A y HL)
        ld      a, (_AR_screen + 3)     ; (más de 255 líneas: la HD)
        or      a, a
        ret     NZ
        pop     hl                      ; (a quien ha llamado a la función)
        ld      a, #E_SERVICIO
        scf
        jp      _ar_result
