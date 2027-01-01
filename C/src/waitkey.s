;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; waitkey.s - AR_WaitKey: atiende lo demás (la ventana, los menús...) hasta que
;; se pulse una tecla que no sea de un control ni de un menú. 0: acabar.

        .module ar_waitkey
        .include "ar.inc"
        .globl  _AR_Update, _ar_waiting, _ar_key

        .area   _CODE
_AR_WaitKey::
        ld      a, (_ar_waiting)        ; (si otra función ya esperaba, luego
        push    af                      ; sigue ella)
        ld      a, #1
        ld      (_ar_waiting), a
1$:
        call    _AR_Update
        ld      a, l
        or      a, a
        jr      Z, 2$
        ld      a, (_ar_waiting)        ; (2: ya la hay)
        dec     a
        jr      Z, 1$
        ld      a, (_ar_key)
        ld      l, a
2$:
        pop     af
        ld      (_ar_waiting), a
        ret
